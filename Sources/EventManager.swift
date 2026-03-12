import Foundation
import EventKit

struct CalendarEvent: Identifiable {
    let id: String
    let title: String
    let startDate: Date
    let endDate: Date
    let isAllDay: Bool
    let color: String // Hex string or similar if we want, currently unneeded but good to have
    
    var timeString: String {
        if isAllDay {
            return "終日"
        }
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        let start = formatter.string(from: startDate)
        let end = formatter.string(from: endDate)
        return "\(start) - \(end)"
    }
}

class EventManager: ObservableObject {
    @Published var events: [CalendarEvent] = []
    @Published var isAuthorized: Bool = false
    @Published var errorMessage: String? = nil
    
    private let store = EKEventStore()
    private var timer: Timer?
    
    init() {
        checkPermission()
        
        // Listen to external calendar changes
        NotificationCenter.default.addObserver(self, selector: #selector(eventStoreChanged), name: .EKEventStoreChanged, object: store)
    }
    
    func checkPermission() {
        let status = EKEventStore.authorizationStatus(for: .event)
        switch status {
        case .authorized:
            self.isAuthorized = true
            self.startAutoRefresh()
        case .notDetermined:
            requestAccess()
        case .denied, .restricted:
            self.isAuthorized = false
            self.errorMessage = "Calendar access denied. Please enable in System Settings > Privacy & Security > Calendars."
        @unknown default:
            break
        }
        
        // For macOS 14+
        if #available(macOS 14.0, *) {
            if status == .fullAccess || status == .writeOnly {
                 self.isAuthorized = true
                 self.startAutoRefresh()
            }
        }
    }
    
    func requestAccess() {
        if #available(macOS 14.0, *) {
            store.requestFullAccessToEvents { [weak self] granted, error in
                DispatchQueue.main.async {
                    if granted {
                        self?.isAuthorized = true
                        self?.startAutoRefresh()
                    } else {
                        self?.isAuthorized = false
                        self?.errorMessage = error?.localizedDescription ?? "Calendar access denied."
                    }
                }
            }
        } else {
            store.requestAccess(to: .event) { [weak self] granted, error in
                DispatchQueue.main.async {
                    if granted {
                        self?.isAuthorized = true
                        self?.startAutoRefresh()
                    } else {
                        self?.isAuthorized = false
                        self?.errorMessage = error?.localizedDescription ?? "Calendar access denied."
                    }
                }
            }
        }
    }
    
    @objc private func eventStoreChanged() {
        DispatchQueue.main.async {
            self.fetchEvents()
        }
    }
    
    func startAutoRefresh() {
        fetchEvents()
        timer?.invalidate()
        // Refresh every 15 mins just in case
        timer = Timer.scheduledTimer(withTimeInterval: 15 * 60, repeats: true) { [weak self] _ in
            self?.fetchEvents()
        }
    }
    
    func stopAutoRefresh() {
        timer?.invalidate()
        timer = nil
    }
    
    func fetchEvents() {
        guard isAuthorized else { return }
        
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            guard let self = self else { return }
            
            // Pass nil to fetch from ALL available calendars
            let calendars = self.store.calendars(for: .event)
            
            // Let's broaden the search to 30 days to ensure we get something
            let now = Date()
            let calendar = Calendar.current
            let todayStart = calendar.startOfDay(for: now)
            guard let endDate = calendar.date(byAdding: .day, value: 30, to: todayStart) else { return }
            
            let predicate = self.store.predicateForEvents(withStart: todayStart, end: endDate, calendars: calendars)
            let ekEvents = self.store.events(matching: predicate)
            
            var debugInfo = ""
            debugInfo += "Found \(calendars.count) calendars.\\n"
            for cal in calendars {
                debugInfo += "- \(cal.title) (type: \(cal.type.rawValue))\\n"
            }
            debugInfo += "Found \(ekEvents.count) raw events matching predicate.\\n"
            
            let mappedEvents = ekEvents.map { ekEvent in
                CalendarEvent(
                    id: ekEvent.eventIdentifier,
                    title: ekEvent.title ?? "Untitled",
                    startDate: ekEvent.startDate,
                    endDate: ekEvent.endDate,
                    isAllDay: ekEvent.isAllDay,
                    color: ""
                )
            }.filter { event in
                if event.isAllDay {
                    return event.endDate > todayStart
                }
                return event.endDate >= now
            }.sorted { $0.startDate < $1.startDate }
            
            DispatchQueue.main.async {
                self.errorMessage = nil
                self.events = Array(mappedEvents.prefix(50))
                
                // If there are still no events, print debug info to the UI temporarily so the user can see it
                if self.events.isEmpty {
                    self.errorMessage = debugInfo
                }
            }
        }
    }
}
