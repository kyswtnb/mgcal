import SwiftUI
import EventKit

struct DailyGridView: View {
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
            // Header Row (Today)
            HStack(spacing: dayColumnSpacing) {
                // Empty corner cell above times
                Text("") // Prevents greedy vertical expansion
                    .frame(width: timeColumnWidth)
                
                let today = Date()
                VStack(spacing: 2) {
                    Text(weekdayFormatter.string(from: today))
                        .font(.system(size: 10, weight: .bold)) // smaller font
                        .foregroundColor(.blue)
                    
                    Text(dayFormatter.string(from: today))
                        .font(.system(size: 12, weight: .bold)) // smaller font
                        .foregroundColor(.white)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 4)
                        .background(Color.blue)
                        .clipShape(Capsule())
                }
                .frame(maxWidth: .infinity)
            }
            .padding(.top, 4) // Reduced padding
            .padding(.bottom, 4)
            .background(Color.black.opacity(0.3)) // Slight header background
            
            Divider().background(Color.gray.opacity(0.3))
            
            // Grid Area
            GeometryReader { geo in
                let availableWidth = geo.size.width - timeColumnWidth
                let exactColumnWidth = max(0, availableWidth)
                
                ScrollView {
                    ScrollViewReader { scrollProxy in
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
                                    .id(hour)
                                }
                            }
                            
                            // Single vertical column divider
                            HStack(spacing: 0) {
                                Color.clear.frame(width: timeColumnWidth)
                                Rectangle()
                                    .fill(Color.gray.opacity(0.2))
                                    .frame(width: 1, height: hourHeight * 24)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                            }
                            
                            // Events layer (Today only)
                            let today = Date()
                            let dayEvents = events.filter { calendar.isDate($0.startDate, inSameDayAs: today) && !$0.isAllDay }
                            
                            ForEach(dayEvents) { event in
                                let yOffset = yOffsetFor(date: event.startDate)
                                let eventHeight = heightFor(startDate: event.startDate, endDate: event.endDate)
                                
                                let xOffset = timeColumnWidth
                                
                                EventBlock(event: event)
                                    .frame(width: exactColumnWidth, height: max(eventHeight, 15)) // Minimum 15px height
                                    .offset(x: xOffset, y: yOffset)
                            }
                            
                            // Red Current Time Line Indicator
                            CurrentTimeGridLine(days: [Date()], timeColumnWidth: timeColumnWidth, exactColumnWidth: exactColumnWidth, dayColumnSpacing: 0, hourHeight: hourHeight)
                            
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
