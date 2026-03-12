import SwiftUI

struct SettingsView: View {
    @AppStorage("displayMode") private var displayMode = "list"
    @AppStorage("windowOpacity") private var windowOpacity = 1.0
    @AppStorage("isClickThrough") private var isClickThrough = false
    
    // We pass the panel so we can live-update opacity
    weak var calendarPanel: CalendarPanel?
    
    var body: some View {
        Form {
            Section(header: Text("Display Mode")) {
                Picker("View Style", selection: $displayMode) {
                    Text("List").tag("list")
                    Text("Daily Grid").tag("daily_grid")
                    Text("Weekly Grid").tag("grid")
                }
                .pickerStyle(SegmentedPickerStyle())
            }
            .padding(.bottom, 10)
            
            Section(header: Text("Appearance")) {
                VStack(alignment: .leading) {
                    Text("Window Opacity: \(String(format: "%.0f%%", windowOpacity * 100))")
                    Slider(value: $windowOpacity, in: 0.1...1.0)
                        .onChange(of: windowOpacity) { newValue in
                            if let panel = calendarPanel {
                                panel.alphaValue = newValue
                            }
                        }
                }
            }
            .padding(.bottom, 10)
            
            Section(header: Text("Behavior")) {
                Toggle("Click-through Mode", isOn: Binding(
                    get: { isClickThrough },
                    set: { newValue in
                        isClickThrough = newValue
                        calendarPanel?.isClickThrough = newValue
                    }
                ))
                Text("When enabled, the UI ignores mouse clicks. To disable, use the Menu Bar icon.")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .frame(width: 400, height: 250)
    }
}
