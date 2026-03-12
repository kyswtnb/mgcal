import SwiftUI

struct CalendarContentView: View {
    @StateObject private var eventManager = EventManager()
    @AppStorage("displayMode") private var displayMode = "list"
    
    private let calendar = Calendar.current
    private let dateFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "M/d (E)"
        f.locale = Locale(identifier: "ja_JP")
        return f
    }()
    
    var body: some View {
        ZStack {
            // Semi-transparent black background, rounded
            Color.black.opacity(0.6)
            
            VStack(spacing: 0) {
                // Grab area
                Rectangle()
                    .fill(Color.clear)
                    .frame(height: 20)
                    .contentShape(Rectangle()) // makes clear area draggable
                
                if let error = eventManager.errorMessage {
                    VStack {
                        Text(error)
                            .foregroundColor(.red)
                            .multilineTextAlignment(.center)
                            .padding()
                        Button("Request Permission") {
                            eventManager.requestAccess()
                        }
                        .padding()
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if !eventManager.isAuthorized {
                    Text("Requesting Calendar Access...")
                        .foregroundColor(.white)
                        .padding()
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if eventManager.events.isEmpty {
                    Text("No upcoming events")
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)
                        .padding()
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    if displayMode == "grid" {
                        WeeklyGridView(events: eventManager.events)
                    } else if displayMode == "daily_grid" {
                        DailyGridView(events: eventManager.events)
                    } else {
                        // Standard List View
                        ScrollView {
                            VStack(alignment: .leading, spacing: 16) {
                                ForEach(groupedEvents.keys.sorted(), id: \.self) { dateKey in
                                    Section(header: 
                                        Text(dateFormatter.string(from: dateKey))
                                            .font(.system(size: 16, weight: .bold, design: .monospaced))
                                            .foregroundColor(Color(nsColor: .lightGray))
                                            .padding(.bottom, 4)
                                    ) {
                                        VStack(alignment: .leading, spacing: 10) {
                                            let todayEvents = groupedEvents[dateKey] ?? []
                                            
                                            ForEach(Array(todayEvents.enumerated()), id: \.element.id) { index, event in
                                                // Check if we need to draw the current time line BEFORE this event
                                                if calendar.isDateInToday(dateKey) {
                                                    let now = Date()
                                                    let previousEventEnd = index > 0 ? todayEvents[index - 1].endDate : calendar.startOfDay(for: now)
                                                    
                                                    if now > previousEventEnd && now <= event.endDate {
                                                        CurrentTimeLine()
                                                            .padding(.vertical, 2)
                                                    }
                                                }
                                                
                                                HStack(alignment: .top, spacing: 12) {
                                                    // Time
                                                    Text(event.timeString)
                                                        .font(.system(size: 14, design: .monospaced))
                                                        .foregroundColor(event.endDate < Date() ? .gray : .white)
                                                        .frame(width: 90, alignment: .leading)
                                                    
                                                    // Title
                                                    Text(event.title)
                                                        .font(.system(size: 14, design: .default))
                                                        .foregroundColor(event.endDate < Date() ? .gray : .white)
                                                        .strikethrough(event.endDate < Date(), color: .gray)
                                                        .lineLimit(2)
                                                    
                                                    Spacer()
                                                }
                                            }
                                            
                                            // Catch-all current time line
                                            if calendar.isDateInToday(dateKey), let lastEvent = todayEvents.last, Date() > lastEvent.endDate {
                                                CurrentTimeLine()
                                                    .padding(.vertical, 2)
                                            }
                                        }
                                    }
                                    Divider().background(Color.gray.opacity(0.3))
                                }
                            }
                            .padding(.horizontal, 16)
                            .padding(.bottom, 20)
                        }
                    }
                }
            }
        }
        .cornerRadius(12)
        .onAppear {
            if eventManager.isAuthorized {
                eventManager.fetchEvents()
            }
        }
    }
    
    // Group events by day
    private var groupedEvents: [Date: [CalendarEvent]] {
        Dictionary(grouping: eventManager.events) { event in
            calendar.startOfDay(for: event.startDate)
        }
    }
}

struct CurrentTimeLine: View {
    @State private var circleSize: CGFloat = 8
    
    var body: some View {
        HStack(spacing: 0) {
            Circle()
                .fill(Color.red)
                .frame(width: circleSize, height: circleSize)
                .offset(x: 4) // Slight offset to align the circle with text edge
            
            Rectangle()
                .fill(Color.red)
                .frame(height: 2)
        }
        .padding(.leading, -8) // Pull to the left slightly
    }
}
