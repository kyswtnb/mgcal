import SwiftUI
import EventKit

struct WeeklyGridView: View {
    var events: [CalendarEvent]
    
    private let calendar = Calendar.current
    
    // Constants for grid drawing
    let hourHeight: CGFloat = 60
    let timeColumnWidth: CGFloat = 40
    let dayColumnSpacing: CGFloat = 4
    
    // Date formats
    private let dayFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "M/d"
        return f
    }()
    
    private let weekdayFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "E"
        f.locale = Locale(identifier: "ja_JP")
        return f
    }()
    
    var body: some View {
        VStack(spacing: 0) {
            // Header Row (Days of the week)
            HStack(spacing: dayColumnSpacing) {
                // Empty corner cell above times
                Text("") // Prevents greedy vertical expansion
                    .frame(width: timeColumnWidth)
                
                let days = weekDays()
                ForEach(days, id: \.self) { day in
                    VStack(spacing: 2) {
                        Text(weekdayFormatter.string(from: day))
                            .font(.system(size: 10, weight: .bold)) // smaller font
                            .foregroundColor(calendar.isDateInToday(day) ? .blue : .gray)
                        
                        Text(dayFormatter.string(from: day))
                            .font(.system(size: 12, weight: .bold)) // smaller font
                            .foregroundColor(.white)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 4)
                            .background(calendar.isDateInToday(day) ? Color.blue : Color.clear)
                            .clipShape(Capsule())
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            .padding(.top, 4) // Reduced padding
            .padding(.bottom, 4)
            .background(Color.black.opacity(0.3)) // Slight header background
            
            Divider().background(Color.gray.opacity(0.3))
            
            // Grid Area wrapped in GeometryReader + ScrollView so we can determine widths and heights
            GeometryReader { geo in
                let availableWidth = geo.size.width - timeColumnWidth
                let days = weekDays()
                // Protect against 0 days to prevent division by zero
                let numDays = max(1, days.count) 
                let exactColumnWidth = max(0, (availableWidth - (CGFloat(numDays - 1) * dayColumnSpacing)) / CGFloat(numDays))
                
                ScrollView {
                    ScrollViewReader { scrollProxy in
                        // Start of internal ZStack that contains the grid and the events
                        ZStack(alignment: .topLeading) {
                            
                            // Background Grid Lines
                            VStack(spacing: 0) {
                                ForEach(0..<25, id: \.self) { hour in
                                    HStack(alignment: .top, spacing: 0) {
                                        // Time label
                                        Text("\(hour):00")
                                            .font(.system(size: 10, design: .monospaced))
                                            .foregroundColor(.gray)
                                            .frame(width: timeColumnWidth, alignment: .trailing)
                                            .padding(.trailing, 4)
                                            .offset(y: -6) // Center text over the line
                                        
                                        // Horizontal Line
                                        Rectangle()
                                            .fill(Color.gray.opacity(0.2))
                                            .frame(height: 1)
                                    }
                                    .frame(height: hourHeight, alignment: .top)
                                    .id(hour) // ID for ScrollViewReader
                                }
                            }
                            
                            // Vertical column dividers
                            HStack(spacing: dayColumnSpacing) {
                                Color.clear.frame(width: timeColumnWidth)
                                ForEach(0..<numDays, id: \.self) { _ in
                                    Rectangle()
                                        .fill(Color.gray.opacity(0.2))
                                        .frame(width: 1, height: hourHeight * 24)
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                }
                            }
                            
                            // Events layer
                            ForEach(days.indices, id: \.self) { index in
                                let day = days[index]
                                let dayEvents = events.filter { calendar.isDate($0.startDate, inSameDayAs: day) && !$0.isAllDay }
                                
                                ForEach(dayEvents) { event in
                                    let yOffset = yOffsetFor(date: event.startDate)
                                    let eventHeight = heightFor(startDate: event.startDate, endDate: event.endDate)
                                    
                                    // The absolute X offset includes the time column, prior columns, and spacing
                                    let xOffset = timeColumnWidth + (CGFloat(index) * (exactColumnWidth + dayColumnSpacing))
                                    
                                    EventBlock(event: event)
                                        .frame(width: exactColumnWidth, height: max(eventHeight, 15)) // Minimum 15px height so tiny events are visible
                                        .offset(x: xOffset, y: yOffset)
                                }
                            }
                            
                            // Red Current Time Line Indicator
                            CurrentTimeGridLine(days: days, timeColumnWidth: timeColumnWidth, exactColumnWidth: exactColumnWidth, dayColumnSpacing: dayColumnSpacing, hourHeight: hourHeight)
                            
                        }
                        .frame(height: hourHeight * 24)
                        .padding(.bottom, 20)
                        .onAppear {
                            // On load, jump to the 8:00 AM position automatically.
                            scrollProxy.scrollTo(8, anchor: .top)
                        }
                    }
                }
            }
        }
    }
    
    // Calculates dates from Sun to Sat for the current week containing today
    private func weekDays() -> [Date] {
        let now = Date()
        guard let weekInterval = calendar.dateInterval(of: .weekOfYear, for: now) else { return [] }
        
        var dates: [Date] = []
        var currentDate = weekInterval.start
        // Add 7 days exactly
        for _ in 0..<7 {
            dates.append(currentDate)
            guard let nextDay = calendar.date(byAdding: .day, value: 1, to: currentDate) else { break }
            currentDate = nextDay
        }
        return dates
    }
    
    // Converts a Date's time component to a pixel Y-offset from top of grid
    private func yOffsetFor(date: Date) -> CGFloat {
        let components = calendar.dateComponents([.hour, .minute], from: date)
        let hour = CGFloat(components.hour ?? 0)
        let minute = CGFloat(components.minute ?? 0)
        
        return (hour * hourHeight) + ((minute / 60.0) * hourHeight)
    }
    
    // Calculates the pixel height of an event based on duration
    private func heightFor(startDate: Date, endDate: Date) -> CGFloat {
        let durationMinutes = endDate.timeIntervalSince(startDate) / 60.0
        return CGFloat(durationMinutes / 60.0) * hourHeight
    }
}

struct EventBlock: View {
    var event: CalendarEvent
    
    var body: some View {
        ZStack(alignment: .topLeading) {
            Color.blue.opacity(0.8) // Can be customized per-event color if added later
                .cornerRadius(4)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(event.title)
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundColor(.white)
                    .lineLimit(1)
                
                // Only show time inside block if duration is long enough so text doesn't overflow wildly
                if endDateDifferencesMinutes(start: event.startDate, end: event.endDate) >= 30 {
                    Text(event.timeString)
                        .font(.system(size: 10, design: .monospaced))
                        .foregroundColor(.white.opacity(0.8))
                        .lineLimit(1)
                }
            }
            .padding(4)
        }
    }
    
    private func endDateDifferencesMinutes(start: Date, end: Date) -> Int {
        return Int(end.timeIntervalSince(start) / 60.0)
    }
}

struct CurrentTimeGridLine: View {
    var days: [Date]
    var timeColumnWidth: CGFloat
    var exactColumnWidth: CGFloat
    var dayColumnSpacing: CGFloat
    var hourHeight: CGFloat
    
    private let calendar = Calendar.current
    @State private var now = Date()
    @State private var timer: Timer?
    
    var body: some View {
        Group {
            if let todayIndex = days.firstIndex(where: { calendar.isDateInToday($0) }) {
                // Calculate position
                let components = calendar.dateComponents([.hour, .minute], from: now)
                let hour = CGFloat(components.hour ?? 0)
                let minute = CGFloat(components.minute ?? 0)
                let yOffset = (hour * hourHeight) + ((minute / 60.0) * hourHeight)
                
                let xOffset = timeColumnWidth + (CGFloat(todayIndex) * (exactColumnWidth + dayColumnSpacing))
                
                HStack(spacing: 0) {
                    Circle()
                        .fill(Color.red)
                        .frame(width: 8, height: 8)
                        .offset(x: -4) // pull circle out to the left edge of the column
                    
                    Rectangle()
                        .fill(Color.red)
                        .frame(width: exactColumnWidth, height: 2)
                }
                .offset(x: xOffset, y: yOffset - 1) // -1 to center the 2px line on the exact y coordinate
                .zIndex(10) // make sure line draws above events
            }
        }
        .onAppear {
            timer = Timer.scheduledTimer(withTimeInterval: 60, repeats: true) { _ in
                now = Date()
            }
        }
        .onDisappear {
            timer?.invalidate()
        }
    }
}
