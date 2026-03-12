# mgcal

`mgcal` is a minimalist, floating macOS calendar widget written entirely in Swift and SwiftUI. It connects directly to your native macOS Calendar (via EventKit) to display your daily schedule in a sleek, non-intrusive way inspired by apps like SentinelClock.

## Features

- **Native macOS Calendar Integration**: securely reads from your local Calendar.app accounts (Google Workspace, iCloud, Exchange, etc.) using Apple's `EventKit`.
- **Always-On-Top Floating Window**: Acts as a permanent widget on your desktop (`NSPanel` with `.floating` level).
- **Multiple Display Modes**:
  - **List View**: A simple, text-based timeline of your day's events.
  - **Daily Grid**: A detailed, single-column view of today's events laid out on a 0:00 - 24:00 time grid.
  - **Weekly Grid**: A 7-day matrix view of your week's events.
- **Current Time Indicator**: A dynamic red line visualizes exactly where you are in your day relative to your schedule.
- **Click-Through Mode**: The window can be locked to ignore mouse clicks, allowing you to interact with windows behind it.
- **Dark Minimalist Aesthetic**: Semi-transparent dark background, rounded corners, monospaced fonts, and strike-throughs for past events.
- **Menu Bar Integration**: Easily toggle the widget's visibility, enable click-through mode, or configure preferences via the menu bar icon.

## Prerequisites

- macOS 13.0 or later
- Swift 5+
- Command Line Tools for Xcode
- A local calendar account configured in macOS Setup (System Settings > Internet Accounts).

## Building & Installation

`mgcal` requires specific macOS entitlements (`NSCalendarsUsageDescription`, `NSCalendarsFullAccessUsageDescription`) to access your calendar data. Therefore, it must be built and **codesigned**.

A Makefile is provided to automate this process.

```bash
# Clone the repository
git clone git@github.com:kyswtnb/mgcal.git
cd mgcal

# Build the universal app bundle (x86_64 and arm64) and sign it
make app
```

The completed, signed application will be located at `build/mgcal.app`.

Alternatively, you can run directly from the terminal (though you won't have the `.app` bundle structure):

```bash
./build/mgcal
```

## Usage

1. **Launch the App**: Open `build/mgcal.app`.
2. **Permissions**: On first launch, macOS will prompt you to grant `mgcal` access to your Calendar. Click "Allow Full Access". (If you deny, the app will show an error and provide a button to re-request).
3. **Menu Bar Options**: Click the calendar icon in your Menu Bar to access:
   - **Toggle Window**: Show or hide the calendar widget.
   - **Toggle Click-Through**: Lock the window in place so that clicks pass through to whatever is behind it.
   - **Preferences...**: Open the settings window.
4. **Preferences**:
   - Change **Display Mode** (List, Daily Grid, Weekly Grid).
   - Adjust **Window Opacity** (10% to 100%).

## Architecture

- `MgcalApp.swift`: Main application entry point and Menu Bar setup.
- `CalendarPanel.swift`: Custom `NSPanel` implementation for the floating, transparent window behavior.
- `EventManager.swift`: `EventKit` wrapper that handles permission requests safely and queries `EKEventStore` for calendar data.
- `CalendarContentView.swift`: Main SwiftUI view that switches between the different view layouts.
- `DailyGridView.swift` & `WeeklyGridView.swift`: Complex 2D grid rendering logic.
- `SettingsView.swift`: Preference controls and AppStorage bindings.

## License

MIT License
