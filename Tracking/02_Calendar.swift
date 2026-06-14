import SwiftUI
import Foundation

// Future integration:
// Calendar events will be the primary source for scheduled tasks.
// Tasks module receives calendar-linked tasks from Calendar.
// Database module can attach files/notes to events.
// Server sync will happen through HTTPS API later.
// Current prototype is runtime mock only.

enum TARSUI {
    enum ColorToken {
        static let black = Color(hex: "#000000")
        static let silver = Color(hex: "#C0C0C0")
        static let dimGray = Color(hex: "#696969")
        static let white = Color(hex: "#F4F4F4")
        static let surface1 = Color(hex: "#111111")
        static let surface2 = Color(hex: "#1A1A1A")
        static let surface3 = Color(hex: "#222222")
        static let surface4 = Color(hex: "#2A2A2A")
        static let surface5 = Color(hex: "#333333")
        static let mutedBlue = Color(hex: "#5F7F8F")
        static let mutedGreen = Color(hex: "#5E7A63")
        static let softAmber = Color(hex: "#9A7B4F")
        static let mutedPurple = Color(hex: "#75618A")
        static let mutedRed = Color(hex: "#8A4F4F")
    }

    static let spacing: CGFloat = 16
    static let smallSpacing: CGFloat = 8
    static let padding: CGFloat = 18
    static let radius: CGFloat = 22
    static let eventRadius: CGFloat = 7
    static let timelineHourHeight: CGFloat = 64
    static let dayNumberFontSizeCompact: CGFloat = 16
    static let dayNumberFontSizeRegular: CGFloat = 18
    static let monthTitleFontSize: CGFloat = 34
    static let weekRowHeightCompact: CGFloat = 84
    static let weekRowHeightBars: CGFloat = 122
    static let weekRowHeightExpanded: CGFloat = 168
    static let eventPillHeightCompact: CGFloat = 7
    static let eventPillHeightBars: CGFloat = 22
    static let eventPillHeightExpanded: CGFloat = 50
    static let eventLaneSpacing: CGFloat = 3
    static let todayCircleSize: CGFloat = 30
    static let dividerOpacity: Double = 0.32
}

@main
struct CalendarPrototypeApp: App {
    var body: some Scene {
        WindowGroup { CalendarRootView() }
    }
}

struct CalendarRootView: View {
    var body: some View {
        NavigationStack { CalendarView() }
            .preferredColorScheme(.dark)
    }
}

enum CalendarDensityMode: String, CaseIterable, Hashable {
    case compact = "Compact"
    case bars = "Bars"
    case expanded = "Expanded"
}

enum CalendarEventColor: String, CaseIterable, Hashable {
    case blue
    case green
    case amber
    case purple
    case gray
    case red

    var background: Color {
        switch self {
        case .blue: return TARSUI.ColorToken.mutedBlue.opacity(0.30)
        case .green: return TARSUI.ColorToken.mutedGreen.opacity(0.32)
        case .amber: return TARSUI.ColorToken.softAmber.opacity(0.36)
        case .purple: return TARSUI.ColorToken.mutedPurple.opacity(0.34)
        case .gray: return TARSUI.ColorToken.silver.opacity(0.18)
        case .red: return TARSUI.ColorToken.mutedRed.opacity(0.36)
        }
    }

    var foreground: Color {
        switch self {
        case .blue: return TARSUI.ColorToken.mutedBlue
        case .green: return TARSUI.ColorToken.mutedGreen
        case .amber: return TARSUI.ColorToken.softAmber
        case .purple: return TARSUI.ColorToken.mutedPurple
        case .gray: return TARSUI.ColorToken.silver
        case .red: return TARSUI.ColorToken.mutedRed
        }
    }

    var label: String {
        switch self {
        case .blue: return "Blue"
        case .green: return "Green"
        case .amber: return "Amber"
        case .purple: return "Purple"
        case .gray: return "Gray"
        case .red: return "Red"
        }
    }
}

struct CalendarEventType: Identifiable, Hashable {
    let id: UUID
    var name: String
    var color: CalendarEventColor
    var icon: String

    static let defaults: [CalendarEventType] = [
        CalendarEventType(id: UUID(), name: "Study", color: .blue, icon: "book"),
        CalendarEventType(id: UUID(), name: "Preparation", color: .gray, icon: "calendar.circle"),
        CalendarEventType(id: UUID(), name: "Deadline", color: .amber, icon: "hourglass"),
        CalendarEventType(id: UUID(), name: "Personal", color: .purple, icon: "star.circle"),
        CalendarEventType(id: UUID(), name: "Critical", color: .red, icon: "exclamationmark.triangle"),
        CalendarEventType(id: UUID(), name: "System", color: .green, icon: "gearshape")
    ]
}

struct CalendarEvent: Identifiable, Hashable {
    let id: UUID
    var title: String
    var startDay: Int
    var endDay: Int
    var month: Int
    var year: Int
    var startTime: String?
    var endTime: String?
    var typeName: String
    var color: CalendarEventColor
    var icon: String
    var notes: String
    var linkedTaskTitles: [String]
}

extension CalendarEvent {
    var isMultiDay: Bool {
        endDay > startDay
    }

    var isAllDay: Bool {
        startTime == nil || endTime == nil
    }

    var durationDays: Int {
        max(1, endDay - startDay + 1)
    }

    var duration: Int {
        durationDays
    }

    func occurs(on day: CalendarDay) -> Bool {
        month == day.month &&
        year == day.year &&
        startDay <= day.day &&
        endDay >= day.day
    }
}

struct CalendarDay: Identifiable, Hashable {
    let id = UUID()
    var day: Int
    var month: Int
    var year: Int
    var isCurrentMonth: Bool
}

struct MonthInfo: Hashable {
    let month: Int
    let year: Int
    let name: String
    let daysInMonth: Int
    let leadingDays: Int

    var days: [CalendarDay] {
        var output: [CalendarDay] = []
        let previousMonth = month == 1 ? 12 : month - 1
        let previousYear = month == 1 ? year - 1 : year
        let previousDays = MonthInfo.daysIn(month: previousMonth, year: previousYear)
        if leadingDays > 0 {
            for day in (previousDays - leadingDays + 1)...previousDays {
                output.append(CalendarDay(day: day, month: previousMonth, year: previousYear, isCurrentMonth: false))
            }
        }
        for day in 1...daysInMonth {
            output.append(CalendarDay(day: day, month: month, year: year, isCurrentMonth: true))
        }
        let nextMonth = month == 12 ? 1 : month + 1
        let nextYear = month == 12 ? year + 1 : year
        var nextDay = 1
        while output.count % 7 != 0 {
            output.append(CalendarDay(day: nextDay, month: nextMonth, year: nextYear, isCurrentMonth: false))
            nextDay += 1
        }
        return output
    }

    static func make(offset: Int) -> MonthInfo {
        let baseMonth = 6
        let baseYear = 2026
        let absolute = baseMonth + offset
        let zeroBased = absolute - 1
        let year = baseYear + floorDiv(zeroBased, 12)
        let month = positiveMod(zeroBased, 12) + 1
        return MonthInfo(
            month: month,
            year: year,
            name: name(for: month),
            daysInMonth: daysIn(month: month, year: year),
            leadingDays: leadingDays(month: month, year: year)
        )
    }

    static func name(for month: Int) -> String {
        ["January", "February", "March", "April", "May", "June", "July", "August", "September", "October", "November", "December"][month - 1]
    }

    static func daysIn(month: Int, year: Int) -> Int {
        switch month {
        case 1, 3, 5, 7, 8, 10, 12: return 31
        case 4, 6, 9, 11: return 30
        case 2: return isLeap(year) ? 29 : 28
        default: return 30
        }
    }

    static func leadingDays(month: Int, year: Int) -> Int {
        var components = DateComponents()
        components.year = year
        components.month = month
        components.day = 1
        let date = Foundation.Calendar.current.date(from: components) ?? Date()
        let weekday = Foundation.Calendar.current.component(.weekday, from: date)
        return (weekday + 5) % 7
    }

    private static func isLeap(_ year: Int) -> Bool {
        (year % 4 == 0 && year % 100 != 0) || year % 400 == 0
    }

    private static func floorDiv(_ value: Int, _ divisor: Int) -> Int {
        let quotient = value / divisor
        let remainder = value % divisor
        return remainder < 0 ? quotient - 1 : quotient
    }

    private static func positiveMod(_ value: Int, _ divisor: Int) -> Int {
        ((value % divisor) + divisor) % divisor
    }
}

struct CalendarView: View {
    @State private var events: [CalendarEvent] = CalendarEvent.mockEvents
    @State private var eventTypes: [CalendarEventType] = CalendarEventType.defaults
    @State private var activeTypeFilter: CalendarEventType?
    @State private var selectedMonthOffset = 0
    @State private var selectedDay = CalendarDay(day: 13, month: 6, year: 2026, isCurrentMonth: true)
    @State private var visuallySelectedDay: CalendarDay?
    @State private var densityMode: CalendarDensityMode = CalendarDensityMode.bars
    @State private var showingAddEvent = false
    @State private var showingSearch = false
    @State private var showingArchive = false
    @State private var showingTypeFilter = false
    @State private var showingDayTimeline = false
    @State private var editingEvent: CalendarEvent?
    @State private var highlightedEventID: UUID?
    @State private var todayTapCount = 0

    private let weekdaySymbols = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"]

    var body: some View {
        GeometryReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: TARSUI.spacing) {
                    topBar
                    densitySelector
                    monthGrid(isCompact: proxy.size.width < 620)
                }
                .padding(proxy.size.width < 620 ? 14 : 20)
                .padding(.bottom, 76)
                .frame(maxWidth: 1100)
                .frame(maxWidth: .infinity)
                .frame(minHeight: proxy.size.height, alignment: .top)
            }
            .background(TARSUI.ColorToken.black.ignoresSafeArea())
            .safeAreaInset(edge: .bottom) {
                todayPanel
                    .padding(.horizontal, proxy.size.width < 620 ? 14 : 20)
                    .padding(.vertical, 10)
                    .background(TARSUI.ColorToken.black.opacity(0.96))
            }
        }
        .sheet(isPresented: $showingDayTimeline, onDismiss: { visuallySelectedDay = nil }) {
            DayTimelineSheet(day: selectedDay, events: $events, eventTypes: eventTypes)
                .presentationDetents([.medium, .large])
        }
        .sheet(isPresented: $showingAddEvent) {
            AddEventSheet(events: $events, selectedDay: selectedDay, eventTypes: eventTypes)
                .presentationDetents([.medium])
                .presentationDragIndicator(.visible)
        }
        .sheet(item: $editingEvent) { event in
            EditEventSheet(event: event, events: $events, eventTypes: eventTypes)
                .presentationDetents([.medium])
                .presentationDragIndicator(.visible)
        }
        .sheet(isPresented: $showingSearch) {
            CalendarSearchSheet(onPickDay: { day in
                selectedDay = day
                selectedMonthOffset = offsetFor(month: day.month, year: day.year)
                showingSearch = false
            })
            .presentationDetents([.medium])
        }
        .sheet(isPresented: $showingArchive) {
            CalendarArchiveSheet(events: events)
                .presentationDetents([.medium, .large])
        }
        .sheet(isPresented: $showingTypeFilter) {
            EventTypeFilterSheet(eventTypes: $eventTypes, activeTypeFilter: $activeTypeFilter)
                .presentationDetents([.medium, .large])
        }
    }

    private var currentMonthInfo: MonthInfo { MonthInfo.make(offset: selectedMonthOffset) }
    private var daysForCurrentMonth: [CalendarDay] { currentMonthInfo.days }
    private var weekRows: [[CalendarDay]] { daysForCurrentMonth.chunked(into: 7) }
    private var filteredEvents: [CalendarEvent] {
        guard let activeTypeFilter else { return events }
        return events.filter { event in event.typeName == activeTypeFilter.name || event.color == activeTypeFilter.color }
    }
    private var eventsForSelectedDay: [CalendarEvent] {
        filteredEvents
            .filter { (event: CalendarEvent) in
                event.month == selectedDay.month &&
                event.year == selectedDay.year &&
                event.startDay <= selectedDay.day &&
                event.endDay >= selectedDay.day
            }
            .sorted { (left: CalendarEvent, right: CalendarEvent) in
                (left.startTime ?? "00:00") < (right.startTime ?? "00:00")
            }
    }

    private var topBar: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 10) {
                Button { changeMonth(-1) } label: { toolbarIcon("chevron.left") }
                YearDigitsView(year: currentMonthInfo.year)
                Spacer()
                Button { showingSearch = true } label: { toolbarIcon("magnifyingglass") }
                Button { showingArchive = true } label: { toolbarIcon("archivebox") }
                Button { showingAddEvent = true } label: { toolbarIcon("plus") }
                Button { changeMonth(1) } label: { toolbarIcon("chevron.right") }
            }
            .buttonStyle(.plain)
            Text(currentMonthInfo.name)
                .font(.system(size: TARSUI.monthTitleFontSize, weight: .semibold, design: .rounded))
                .foregroundStyle(TARSUI.ColorToken.white)
                .lineLimit(1)
        }
    }

    private var densitySelector: some View {
        HStack(spacing: 8) {
            ForEach(CalendarDensityMode.allCases, id: \.self) { mode in
                Button(mode.rawValue) { densityMode = mode }
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(densityMode == mode ? TARSUI.ColorToken.black : TARSUI.ColorToken.silver)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(densityMode == mode ? TARSUI.ColorToken.silver : TARSUI.ColorToken.surface3)
                    .clipShape(Capsule())
                    .buttonStyle(.plain)
            }
        }
    }

    private func handleEventDoubleTap(_ event: CalendarEvent) {
        highlightedEventID = event.id
        editingEvent = event
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
            if highlightedEventID == event.id {
                highlightedEventID = nil
            }
        }
    }

    private func monthGrid(isCompact: Bool) -> some View {
        VStack(spacing: 0) {
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 0), count: 7), spacing: 0) {
                ForEach(weekdaySymbols, id: \.self) { weekday in
                    Text(weekday)
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(TARSUI.ColorToken.dimGray)
                        .frame(maxWidth: .infinity)
                        .padding(.bottom, 8)
                }
            }
            ForEach(Array(weekRows.indices), id: \.self) { rowIndex in
                WeekRow(
                    days: weekRows[rowIndex],
                    events: filteredEvents,
                    densityMode: densityMode,
                    selectedDay: visuallySelectedDay,
                    highlightedEventID: highlightedEventID,
                    isCompact: isCompact,
                    onSelectDay: { day in
                        visuallySelectedDay = day
                        selectedDay = day
                        showingDayTimeline = true
                    },
                    onDoubleTapEvent: handleEventDoubleTap
                )
                if rowIndex != weekRows.count - 1 {
                    Rectangle()
                        .fill(TARSUI.ColorToken.dimGray.opacity(TARSUI.dividerOpacity))
                        .frame(height: 1)
                }
            }
        }
        .frame(maxWidth: .infinity)
        .clipped()
    }

    private var todayPanel: some View {
        HStack(spacing: 10) {
            Button("Today") { handleTodayTap() }
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(TARSUI.ColorToken.black)
                .padding(.horizontal, 14)
                .padding(.vertical, 9)
                .background(TARSUI.ColorToken.silver)
                .clipShape(Capsule())
                .buttonStyle(.plain)
            Spacer()
            Text(activeTypeFilter == nil ? "All Events" : (activeTypeFilter?.name ?? "Filter"))
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(TARSUI.ColorToken.dimGray)
                .lineLimit(1)
            Button { showingTypeFilter = true } label: { toolbarIcon("slider.horizontal.3") }.buttonStyle(.plain)
        }
    }

    private func changeMonth(_ delta: Int) {
        selectedMonthOffset += delta
        let info = currentMonthInfo
        selectedDay = CalendarDay(day: min(selectedDay.day, info.daysInMonth), month: info.month, year: info.year, isCurrentMonth: true)
    }

    private func handleTodayTap() {
        todayTapCount += 1
        selectedMonthOffset = 0
        selectedDay = CalendarDay(day: 13, month: 6, year: 2026, isCurrentMonth: true)
        visuallySelectedDay = selectedDay
        showingDayTimeline = true
    }

    private func offsetFor(month: Int, year: Int) -> Int {
        (year - 2026) * 12 + (month - 6)
    }

    private func toolbarIcon(_ name: String) -> some View {
        Image(systemName: name)
            .font(.system(size: 15, weight: .semibold))
            .foregroundStyle(TARSUI.ColorToken.silver)
            .frame(width: 34, height: 34)
            .background(TARSUI.ColorToken.surface2)
            .clipShape(Circle())
    }
}

struct YearDigitsView: View {
    let year: Int
    private var digits: [String] { Array(String(year)).map(String.init) }

    var body: some View {
        HStack(spacing: 0) {
            ForEach(Array(digits.indices), id: \.self) { index in
                Text(digits[index])
                    .font(.system(size: 20, weight: .semibold, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(TARSUI.ColorToken.dimGray)
                    .frame(width: 12, alignment: .center)
            }
        }
        .fixedSize(horizontal: true, vertical: false)
        .frame(minWidth: 52, alignment: .leading)
    }
}

struct DayNumberView: View {
    let day: CalendarDay
    let isSelected: Bool
    let isToday: Bool
    var isWeekend: Bool = false
    let isCompact: Bool

    var body: some View {
        Text("\(day.day)")
            .font(.system(size: isCompact ? TARSUI.dayNumberFontSizeCompact : TARSUI.dayNumberFontSizeRegular, weight: isToday ? .bold : .semibold, design: .rounded))
            .monospacedDigit()
            .foregroundStyle(foreground)
            .lineLimit(1)
            .minimumScaleFactor(0.75)
            .frame(width: TARSUI.todayCircleSize, height: TARSUI.todayCircleSize)
            .background(background)
            .clipShape(Circle())
            .overlay(Circle().stroke(isSelected && !isToday ? TARSUI.ColorToken.silver.opacity(0.65) : Color.clear, lineWidth: 1))
    }

    private var foreground: Color {
        if isToday { return TARSUI.ColorToken.black }
        if !day.isCurrentMonth { return TARSUI.ColorToken.dimGray.opacity(0.65) }
        if isWeekend { return TARSUI.ColorToken.dimGray }
        return TARSUI.ColorToken.white
    }

    private var background: Color {
        if isToday { return TARSUI.ColorToken.mutedRed }
        if isSelected { return TARSUI.ColorToken.surface4 }
        return Color.clear
    }
}

struct EventPill: View {
    let event: CalendarEvent
    var day: CalendarDay? = nil
    let mode: CalendarDensityMode
    let availableWidth: CGFloat

    var body: some View {
        HStack(spacing: 4) {
            if mode == CalendarDensityMode.compact {
                RoundedRectangle(cornerRadius: 2, style: .continuous)
                    .fill(event.color.foreground)
                    .frame(width: event.isMultiDay ? 16 : 8, height: 5)
            } else if mode == CalendarDensityMode.bars && !shouldShowTitle {
                Spacer(minLength: 0)
                Image(systemName: event.icon)
                    .font(.system(size: 12, weight: .semibold))
                Spacer(minLength: 0)
            } else if mode == CalendarDensityMode.expanded {
                VStack(alignment: expandedAlignment, spacing: 3) {
                    Text(displayTitle(event.title, availableWidth: availableWidth, isMultiDay: event.isMultiDay))
                        .font(.system(size: 12, weight: .semibold))
                        .lineLimit(1)
                    eventTimeView(event: event, availableWidth: availableWidth)
                }
            } else {
                Image(systemName: event.icon)
                    .font(.system(size: 12, weight: .semibold))
                if shouldShowTitle {
                    Text(event.title)
                        .font(.system(size: 10, weight: .semibold))
                        .lineLimit(1)
                }
            }
        }
        .foregroundStyle(event.color.foreground)
        .padding(.horizontal, mode == CalendarDensityMode.compact ? 0 : 5)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: frameAlignment)
        .background(event.color.background)
        .clipShape(RoundedRectangle(cornerRadius: mode == CalendarDensityMode.compact ? 3 : TARSUI.eventRadius, style: .continuous))
    }

    private var shouldShowTitle: Bool {
        if mode == CalendarDensityMode.compact { return false }
        if mode == CalendarDensityMode.expanded { return true }
        return availableWidth >= 78
    }

    private var expandedTitleFits: Bool {
        !event.isMultiDay && displayTitle(event.title, availableWidth: availableWidth, isMultiDay: false) == event.title
    }

    private var expandedAlignment: HorizontalAlignment {
        expandedTitleFits ? .center : .leading
    }

    private var frameAlignment: Alignment {
        if mode == CalendarDensityMode.bars && !shouldShowTitle { return .center }
        if mode == CalendarDensityMode.expanded && expandedTitleFits { return .center }
        return .leading
    }

    private func displayTitle(_ title: String, availableWidth: CGFloat, isMultiDay: Bool) -> String {
        let averageCharWidth: CGFloat = 7.0
        let maxChars = Swift.max(4, Int(availableWidth / averageCharWidth))
        if maxChars >= title.count { return title }
        if isMultiDay { return String(title.prefix(Swift.max(5, maxChars))) }
        return String(title.prefix(Swift.min(5, title.count)))
    }

    @ViewBuilder
    private func eventTimeView(event: CalendarEvent, availableWidth: CGFloat) -> some View {
        if let start = event.startTime, let end = event.endTime {
            if availableWidth >= 90 {
                Text("\(start)-\(end)")
                    .font(.system(size: 10, weight: .medium))
                    .foregroundStyle(event.color.foreground.opacity(0.82))
                    .lineLimit(1)
            } else {
                VStack(alignment: expandedAlignment, spacing: 0) {
                    Text("\(start)-")
                        .font(.system(size: 10, weight: .medium))
                        .foregroundStyle(event.color.foreground.opacity(0.82))
                        .lineLimit(1)
                    Text(end)
                        .font(.system(size: 10, weight: .medium))
                        .foregroundStyle(event.color.foreground.opacity(0.82))
                        .lineLimit(1)
                }
            }
        }
    }
}

struct WeekRow: View {
    let days: [CalendarDay]
    let events: [CalendarEvent]
    let densityMode: CalendarDensityMode
    let selectedDay: CalendarDay?
    let highlightedEventID: UUID?
    let isCompact: Bool
    let onSelectDay: (CalendarDay) -> Void
    let onDoubleTapEvent: (CalendarEvent) -> Void

    private var visibleEvents: [CalendarEvent] {
        events.filter { (event: CalendarEvent) in
            days.contains { (day: CalendarDay) in
                event.occurs(on: day)
            }
        }
    }

    private var weekStart: Int { days.map(\.day).min() ?? 1 }
    private var weekEnd: Int { days.map(\.day).max() ?? 7 }
    private var lanes: [[CalendarEvent]] { packEventsIntoLanes(events: visibleEvents, weekStart: weekStart, weekEnd: weekEnd) }

    private var numberRowHeight: CGFloat { 42 }
    private var laneHeight: CGFloat {
        switch densityMode {
        case .compact: return 8
        case .bars: return 25
        case .expanded: return 56
        }
    }
    private var maxLaneCount: Int {
        switch densityMode {
        case .compact: return lanes.count
        case .bars: return Swift.max(1, lanes.count)
        case .expanded: return Swift.max(1, lanes.count)
        }
    }
    private var shownLaneCount: Int { Swift.min(maxLaneCount, lanes.count) }
    private var hiddenCount: Int { 0 }
    private var visibleLanes: [[CalendarEvent]] { Array(lanes.prefix(shownLaneCount)) }

    private var eventAreaHeight: CGFloat {
        Swift.max(laneHeight, CGFloat(Swift.max(1, shownLaneCount)) * laneHeight)
    }
    private var rowHeight: CGFloat { numberRowHeight + eventAreaHeight + 8 }

    var body: some View {
        VStack(spacing: 4) {
            HStack(alignment: .top, spacing: 0) {
                ForEach(Array(days.indices), id: \.self) { index in
                    let day = days[index]
                    VStack {
                        DayNumberView(
                            day: day,
                            isSelected: sameDay(day, selectedDay),
                            isToday: day.day == 13 && day.month == 6 && day.year == 2026,
                            isWeekend: index >= 5,
                            isCompact: isCompact
                        )
                        .frame(width: 44, height: 44)
                        .contentShape(Rectangle())
                        .onTapGesture { onSelectDay(day) }
                    }
                    .frame(maxWidth: .infinity, minHeight: numberRowHeight, alignment: .top)
                }
            }
            EventLaneArea(
                days: days,
                lanes: visibleLanes,
                hiddenCount: hiddenCount,
                densityMode: densityMode,
                laneHeight: laneHeight,
                highlightedEventID: highlightedEventID,
                onDoubleTapEvent: onDoubleTapEvent
            )
            .frame(height: eventAreaHeight)
        }
        .frame(maxWidth: .infinity)
        .frame(height: rowHeight)
        .clipped()
    }

    private func sameDay(_ left: CalendarDay, _ right: CalendarDay?) -> Bool {
        guard let right else { return false }
        return left.day == right.day && left.month == right.month && left.year == right.year
    }
}

struct EventTapContainer<Content: View>: View {
    let event: CalendarEvent
    let isHighlighted: Bool
    let onDoubleTapEvent: (CalendarEvent) -> Void
    let content: Content

    init(event: CalendarEvent, isHighlighted: Bool, onDoubleTapEvent: @escaping (CalendarEvent) -> Void, @ViewBuilder content: () -> Content) {
        self.event = event
        self.isHighlighted = isHighlighted
        self.onDoubleTapEvent = onDoubleTapEvent
        self.content = content()
    }

    var body: some View {
        ZStack {
            content
        }
        .contentShape(Rectangle())
        .brightness(isHighlighted ? 0.08 : 0)
        .overlay(
            RoundedRectangle(cornerRadius: TARSUI.eventRadius, style: .continuous)
                .stroke(isHighlighted ? TARSUI.ColorToken.silver.opacity(0.95) : Color.clear, lineWidth: 2)
        )
        .animation(.easeInOut(duration: 0.12), value: isHighlighted)
        .onTapGesture(count: 2) {
            onDoubleTapEvent(event)
        }
    }
}

struct EventSegmentShape: Shape {
    var roundLeft: Bool
    var roundRight: Bool
    var radius: CGFloat

    func path(in rect: CGRect) -> Path {
        let r = min(radius, rect.height / 2, rect.width / 2)
        var path = Path()
        path.move(to: CGPoint(x: roundLeft ? rect.minX + r : rect.minX, y: rect.minY))
        path.addLine(to: CGPoint(x: roundRight ? rect.maxX - r : rect.maxX, y: rect.minY))
        if roundRight {
            path.addQuadCurve(to: CGPoint(x: rect.maxX, y: rect.minY + r), control: CGPoint(x: rect.maxX, y: rect.minY))
            path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY - r))
            path.addQuadCurve(to: CGPoint(x: rect.maxX - r, y: rect.maxY), control: CGPoint(x: rect.maxX, y: rect.maxY))
        } else {
            path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        }
        path.addLine(to: CGPoint(x: roundLeft ? rect.minX + r : rect.minX, y: rect.maxY))
        if roundLeft {
            path.addQuadCurve(to: CGPoint(x: rect.minX, y: rect.maxY - r), control: CGPoint(x: rect.minX, y: rect.maxY))
            path.addLine(to: CGPoint(x: rect.minX, y: rect.minY + r))
            path.addQuadCurve(to: CGPoint(x: rect.minX + r, y: rect.minY), control: CGPoint(x: rect.minX, y: rect.minY))
        } else {
            path.addLine(to: CGPoint(x: rect.minX, y: rect.minY))
        }
        path.closeSubpath()
        return path
    }
}

struct EventLaneArea: View {
    let days: [CalendarDay]
    let lanes: [[CalendarEvent]]
    let hiddenCount: Int
    let densityMode: CalendarDensityMode
    let laneHeight: CGFloat
    let highlightedEventID: UUID?
    let onDoubleTapEvent: (CalendarEvent) -> Void

    var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .topLeading) {
                HStack(spacing: 0) {
                    ForEach(days) { _ in
                        Rectangle()
                            .fill(Color.clear)
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                    }
                }
                ForEach(Array(lanes.indices), id: \.self) { laneIndex in
                    ForEach(lanes[laneIndex]) { event in
                        if let segment = segmentFor(event, totalWidth: proxy.size.width) {
                            EventTapContainer(event: event, isHighlighted: highlightedEventID == event.id, onDoubleTapEvent: onDoubleTapEvent) {
                                ContinuousEventBar(
                                    event: event,
                                    mode: densityMode,
                                    availableWidth: segment.width,
                                    isMultiDay: event.isMultiDay,
                                    roundLeft: segment.roundLeft,
                                    roundRight: segment.roundRight
                                )
                            }
                            .frame(width: segment.width, height: barHeight)
                            .position(x: segment.x + segment.width / 2, y: CGFloat(laneIndex) * laneHeight + barHeight / 2)
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .clipped()
        }
    }

    private var barHeight: CGFloat {
        switch densityMode {
        case .compact: return 5
        case .bars: return 22
        case .expanded: return 50
        }
    }

    private func segmentFor(_ event: CalendarEvent, totalWidth: CGFloat) -> (x: CGFloat, width: CGFloat, roundLeft: Bool, roundRight: Bool)? {
        let matchingIndices = Array(days.indices).filter { index in event.occurs(on: days[index]) }
        guard let first = matchingIndices.first, let last = matchingIndices.last else { return nil }
        let inset: CGFloat = densityMode == .compact ? 1 : 2
        let dayWidth = totalWidth / 7
        let x = CGFloat(first) * dayWidth + inset
        let width = CGFloat(last - first + 1) * dayWidth - inset * 2
        let segmentStart = days[first].day
        let segmentEnd = days[last].day
        let isRealStart = segmentStart == event.startDay
        let isRealEnd = segmentEnd == event.endDay
        return (x: x, width: Swift.max(4, width), roundLeft: isRealStart, roundRight: isRealEnd)
    }
}

struct ContinuousEventBar: View {
    let event: CalendarEvent
    let mode: CalendarDensityMode
    let availableWidth: CGFloat
    let isMultiDay: Bool
    var roundLeft: Bool = true
    var roundRight: Bool = true

    var body: some View {
        HStack(spacing: 4) {
            if mode == CalendarDensityMode.compact {
                EmptyView()
            } else if mode == CalendarDensityMode.bars && !shouldShowTitle {
                Spacer(minLength: 0)
                Image(systemName: event.icon)
                    .font(.system(size: 12, weight: .semibold))
                Spacer(minLength: 0)
            } else if mode == CalendarDensityMode.expanded {
                VStack(alignment: expandedAlignment, spacing: 3) {
                    Text(displayTitle(event.title, availableWidth: availableWidth, isMultiDay: isMultiDay))
                        .font(.system(size: 12, weight: .semibold))
                        .lineLimit(1)
                    eventTimeView(event: event, availableWidth: availableWidth)
                }
            } else {
                Image(systemName: event.icon)
                    .font(.system(size: 12, weight: .semibold))
                if shouldShowTitle {
                    Text(event.title)
                        .font(.system(size: 10, weight: .semibold))
                        .lineLimit(1)
                }
            }
        }
        .foregroundStyle(event.color.foreground)
        .padding(.horizontal, mode == CalendarDensityMode.compact ? 0 : 5)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: frameAlignment)
        .background(event.color.background)
        .clipShape(EventSegmentShape(roundLeft: roundLeft, roundRight: roundRight, radius: mode == CalendarDensityMode.compact ? 3 : TARSUI.eventRadius))
    }

    private var shouldShowTitle: Bool {
        if mode == CalendarDensityMode.compact { return false }
        if mode == CalendarDensityMode.expanded { return true }
        return availableWidth >= 78
    }

    private var expandedTitleFits: Bool {
        !isMultiDay && displayTitle(event.title, availableWidth: availableWidth, isMultiDay: false) == event.title
    }

    private var expandedAlignment: HorizontalAlignment {
        expandedTitleFits ? .center : .leading
    }

    private var frameAlignment: Alignment {
        if mode == CalendarDensityMode.bars && !shouldShowTitle { return .center }
        if mode == CalendarDensityMode.expanded && expandedTitleFits { return .center }
        return .leading
    }

    private func displayTitle(_ title: String, availableWidth: CGFloat, isMultiDay: Bool) -> String {
        let averageCharWidth: CGFloat = 7.0
        let maxChars = Swift.max(4, Int(availableWidth / averageCharWidth))
        if maxChars >= title.count { return title }
        if isMultiDay { return String(title.prefix(Swift.max(5, maxChars))) }
        return String(title.prefix(Swift.min(5, title.count)))
    }

    @ViewBuilder
    private func eventTimeView(event: CalendarEvent, availableWidth: CGFloat) -> some View {
        if let start = event.startTime, let end = event.endTime {
            if availableWidth >= 90 {
                Text("\(start)-\(end)")
                    .font(.system(size: 10, weight: .medium))
                    .foregroundStyle(event.color.foreground.opacity(0.82))
                    .lineLimit(1)
            } else {
                VStack(alignment: expandedAlignment, spacing: 0) {
                    Text("\(start)-")
                        .font(.system(size: 10, weight: .medium))
                        .foregroundStyle(event.color.foreground.opacity(0.82))
                        .lineLimit(1)
                    Text(end)
                        .font(.system(size: 10, weight: .medium))
                        .foregroundStyle(event.color.foreground.opacity(0.82))
                        .lineLimit(1)
                }
            }
        }
    }
}

func packEventsIntoLanes(events: [CalendarEvent], weekStart: Int, weekEnd: Int) -> [[CalendarEvent]] {
    let sorted = events.sorted { (left: CalendarEvent, right: CalendarEvent) in
        if left.isMultiDay != right.isMultiDay { return left.isMultiDay && !right.isMultiDay }
        if left.duration != right.duration { return left.duration > right.duration }
        if left.isAllDay != right.isAllDay { return left.isAllDay && !right.isAllDay }
        return left.startDay < right.startDay
    }
    var lanes: [[CalendarEvent]] = []
    for event in sorted {
        var placed = false
        for index in lanes.indices {
            let overlapsLane = lanes[index].contains { existing in
                eventsOverlap(event, existing, weekStart: weekStart, weekEnd: weekEnd)
            }
            if !overlapsLane {
                lanes[index].append(event)
                placed = true
                break
            }
        }
        if !placed { lanes.append([event]) }
    }
    return lanes
}

private func eventsOverlap(_ left: CalendarEvent, _ right: CalendarEvent, weekStart: Int, weekEnd: Int) -> Bool {
    let leftStart = Swift.max(left.startDay, weekStart)
    let leftEnd = Swift.min(left.endDay, weekEnd)
    let rightStart = Swift.max(right.startDay, weekStart)
    let rightEnd = Swift.min(right.endDay, weekEnd)
    return leftStart <= rightEnd && rightStart <= leftEnd
}

struct EventAgendaRow: View {
    let event: CalendarEvent

    var body: some View {
        HStack(spacing: 8) {
            EventPill(event: event, day: CalendarDay(day: event.startDay, month: event.month, year: event.year, isCurrentMonth: true), mode: CalendarDensityMode.bars, availableWidth: 160)
                .frame(height: 22)
            Spacer()
            Text(timeText)
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(TARSUI.ColorToken.dimGray)
                .lineLimit(1)
        }
    }

    private var timeText: String {
        guard let start = event.startTime, let end = event.endTime else { return event.endDay > event.startDay ? "\(event.startDay)-\(event.endDay)" : "All day" }
        return "\(start)-\(end)"
    }
}

struct DayTimelineSheet: View {
    let day: CalendarDay
    @Binding var events: [CalendarEvent]
    let eventTypes: [CalendarEventType]
    @State private var showingAddEvent = false
    @State private var editingEvent: CalendarEvent?
    @State private var highlightedEventID: UUID?
    private let hours = Array(0...23)

    private var dayEvents: [CalendarEvent] {
        events
            .filter { (event: CalendarEvent) in
                event.month == day.month &&
                event.year == day.year &&
                event.startDay <= day.day &&
                event.endDay >= day.day
            }
            .sorted { (left: CalendarEvent, right: CalendarEvent) in
                (left.startTime ?? "00:00") < (right.startTime ?? "00:00")
            }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    TARSSectionHeader(title: "\(MonthInfo.name(for: day.month)) \(day.day)", subtitle: "Day timeline")
                    Spacer()
                    Button { showingAddEvent = true } label: { Image(systemName: "plus").foregroundStyle(TARSUI.ColorToken.silver) }.buttonStyle(.plain)
                }
                if !allDayEvents.isEmpty {
                    TARSCard {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("All-day")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundStyle(TARSUI.ColorToken.dimGray)
                            ForEach(allDayEvents) { event in
                                EventTapContainer(event: event, isHighlighted: highlightedEventID == event.id, onDoubleTapEvent: handleEventDoubleTap) {
                                    EventPill(event: event, day: day, mode: CalendarDensityMode.bars, availableWidth: 240)
                                }
                                .frame(maxWidth: .infinity, minHeight: 22, maxHeight: 22, alignment: .leading)
                            }
                        }
                    }
                }
                TARSCard {
                    VStack(spacing: 0) {
                        ForEach(hours, id: \.self) { hour in
                            TimelineHourRow(hour: hour, events: eventsFor(hour: hour), highlightedEventID: highlightedEventID, onDoubleTapEvent: handleEventDoubleTap)
                        }
                    }
                }
                if hasOverlap {
                    Text("Overlap mock: concurrent events are shown side by side inside the same hour row.")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(TARSUI.ColorToken.dimGray)
                }
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 18)
        }
        .background(TARSUI.ColorToken.black.ignoresSafeArea())
        .sheet(isPresented: $showingAddEvent) {
            AddEventSheet(events: $events, selectedDay: day, eventTypes: eventTypes)
                .presentationDetents([.medium])
                .presentationDragIndicator(.visible)
        }
        .sheet(item: $editingEvent) { event in
            EditEventSheet(event: event, events: $events, eventTypes: eventTypes)
                .presentationDetents([.medium])
                .presentationDragIndicator(.visible)
        }
    }

    private func handleEventDoubleTap(_ event: CalendarEvent) {
        highlightedEventID = event.id
        editingEvent = event
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
            if highlightedEventID == event.id {
                highlightedEventID = nil
            }
        }
    }

    private var allDayEvents: [CalendarEvent] {
        dayEvents.filter { event in event.startTime == nil || event.endDay > event.startDay }
    }

    private var timedEvents: [CalendarEvent] {
        dayEvents.filter { event in event.startTime != nil && event.endDay == event.startDay }
    }

    private var hasOverlap: Bool {
        timedEvents.contains { event in timedEvents.contains { other in event.id != other.id && event.startTime == other.startTime } }
    }

    private func eventsFor(hour: Int) -> [CalendarEvent] {
        let prefix = hour < 10 ? "0\(hour)" : "\(hour)"
        return timedEvents.filter { event in (event.startTime ?? "").hasPrefix(prefix) }
    }
}

struct TimelineHourRow: View {
    let hour: Int
    let events: [CalendarEvent]
    let highlightedEventID: UUID?
    let onDoubleTapEvent: (CalendarEvent) -> Void

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Text(hourLabel)
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(TARSUI.ColorToken.dimGray)
                .frame(width: 56, alignment: .leading)
            if events.isEmpty {
                Rectangle().fill(TARSUI.ColorToken.dimGray.opacity(0.18)).frame(height: 1).padding(.top, 13)
            } else if events.count == 1 {
                HStack(spacing: 6) {
                    timelineEventCard(events[0])
                    Spacer(minLength: 0)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            } else if events.count == 2 {
                HStack(spacing: 6) {
                    ForEach(events) { event in
                        timelineEventCard(event)
                    }
                    Spacer(minLength: 0)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        ForEach(events) { event in
                            timelineEventCard(event)
                        }
                    }
                    .padding(.vertical, 2)
                }
            }
        }
        .padding(.vertical, 5)
        .frame(minHeight: TARSUI.timelineHourHeight, alignment: .top)
    }

    private var hourLabel: String { hour < 10 ? "0\(hour):00" : "\(hour):00" }

    private func timelineEventCard(_ event: CalendarEvent) -> some View {
        EventTapContainer(event: event, isHighlighted: highlightedEventID == event.id, onDoubleTapEvent: onDoubleTapEvent) {
            VStack(alignment: .leading, spacing: 4) {
                EventPill(event: event, day: CalendarDay(day: event.startDay, month: event.month, year: event.year, isCurrentMonth: true), mode: CalendarDensityMode.bars, availableWidth: 160)
                    .frame(height: 22)
                Text("\(event.startTime ?? "All day")-\(event.endTime ?? "") · \(event.linkedTaskTitles.count) tasks")
                    .font(.system(size: 10, weight: .medium)).foregroundStyle(TARSUI.ColorToken.silver).lineLimit(1)
                Text(event.notes).font(.system(size: 10, weight: .medium)).foregroundStyle(TARSUI.ColorToken.dimGray).lineLimit(1)
            }
            .padding(8)
            .frame(width: 180, alignment: .leading)
            .background(TARSUI.ColorToken.surface2)
            .clipShape(RoundedRectangle(cornerRadius: TARSUI.eventRadius, style: .continuous))
            .clipped()
        }
    }
}

struct DateTimeDraft: Hashable {
    var month: Int
    var day: Int
    var hour: Int
    var minute: Int

    var monthName: String { MonthInfo.name(for: month) }
    var shortMonthName: String { String(monthName.prefix(3)) }
    var timeText: String { String(format: "%02d:%02d", hour, minute) }
    var displayText: String { "\(shortMonthName) \(day) · \(timeText)" }
}

struct AddEventSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var events: [CalendarEvent]
    let selectedDay: CalendarDay
    let eventTypes: [CalendarEventType]
    @State private var title = ""
    @State private var startDraft: DateTimeDraft
    @State private var endDraft: DateTimeDraft
    @State private var selectedTypeName: String
    @State private var notes = ""
    @State private var showingStartPicker = false
    @State private var showingEndPicker = false

    init(events: Binding<[CalendarEvent]>, selectedDay: CalendarDay, eventTypes: [CalendarEventType]) {
        _events = events
        self.selectedDay = selectedDay
        self.eventTypes = eventTypes
        _startDraft = State(initialValue: DateTimeDraft(month: selectedDay.month, day: selectedDay.day, hour: 15, minute: 30))
        _endDraft = State(initialValue: DateTimeDraft(month: selectedDay.month, day: selectedDay.day, hour: 16, minute: 30))
        _selectedTypeName = State(initialValue: eventTypes.first?.name ?? "Study")
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                TARSSectionHeader(title: "Add Event", subtitle: "Runtime calendar mock")
                TARSCard {
                    VStack(alignment: .leading, spacing: 12) {
                        field("Title", text: $title)
                        DateTimeRow(title: "Start", value: startDraft.displayText) { showingStartPicker = true }
                        DateTimeRow(title: "End", value: endDraft.displayText) { showingEndPicker = true }
                        EventTypeSelector(types: eventTypes, selectedTypeName: $selectedTypeName)
                        Text("Start and End use wheel pickers so the keyboard is not the main path.")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundStyle(TARSUI.ColorToken.dimGray)
                            .fixedSize(horizontal: false, vertical: true)
                        TextEditor(text: $notes)
                            .frame(minHeight: 88)
                            .scrollContentBackground(.hidden)
                            .foregroundStyle(TARSUI.ColorToken.white)
                            .padding(10)
                            .background(TARSUI.ColorToken.surface3)
                            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                            .overlay(alignment: .topLeading) {
                                if notes.isEmpty {
                                    Text("Notes / Extra info")
                                        .font(.system(size: 13, weight: .medium))
                                        .foregroundStyle(TARSUI.ColorToken.dimGray)
                                        .padding(.horizontal, 16)
                                        .padding(.vertical, 18)
                                }
                            }
                        Button("Create Event") { createEvent() }
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(TARSUI.ColorToken.black)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 9)
                            .background(TARSUI.ColorToken.silver)
                            .clipShape(Capsule())
                            .buttonStyle(.plain)
                    }
                }
            }
            .padding(18)
        }
        .background(TARSUI.ColorToken.black.ignoresSafeArea())
        .sheet(isPresented: $showingStartPicker) {
            DateTimePickerSheet(title: "Start", draft: $startDraft)
                .presentationDetents([.medium])
                .presentationDragIndicator(.visible)
        }
        .sheet(isPresented: $showingEndPicker) {
            DateTimePickerSheet(title: "End", draft: $endDraft)
                .presentationDetents([.medium])
                .presentationDragIndicator(.visible)
        }
    }

    private func field(_ placeholder: String, text: Binding<String>) -> some View {
        TextField(placeholder, text: text)
            .textFieldStyle(.plain)
            .padding(12)
            .foregroundStyle(TARSUI.ColorToken.white)
            .background(TARSUI.ColorToken.surface3)
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    private func createEvent() {
        guard !title.isEmpty else { return }
        let type = eventTypes.first { $0.name == selectedTypeName } ?? CalendarEventType.defaults[0]
        let startDay = startDraft.day
        let endDay = startDraft.month == endDraft.month ? Swift.max(startDay, endDraft.day) : endDraft.day
        events.append(CalendarEvent(
            id: UUID(),
            title: title,
            startDay: startDay,
            endDay: endDay,
            month: startDraft.month,
            year: selectedDay.year,
            startTime: startDraft.timeText,
            endTime: endDraft.timeText,
            typeName: type.name,
            color: type.color,
            icon: type.icon,
            notes: notes.isEmpty ? "Runtime event mock" : notes,
            linkedTaskTitles: []
        ))
        dismiss()
    }
}

struct EditEventSheet: View {
    @Environment(\.dismiss) private var dismiss
    let event: CalendarEvent
    @Binding var events: [CalendarEvent]
    let eventTypes: [CalendarEventType]
    @State private var title: String
    @State private var startDraft: DateTimeDraft
    @State private var endDraft: DateTimeDraft
    @State private var selectedTypeName: String
    @State private var notes: String
    @State private var showingStartPicker = false
    @State private var showingEndPicker = false

    init(event: CalendarEvent, events: Binding<[CalendarEvent]>, eventTypes: [CalendarEventType]) {
        self.event = event
        _events = events
        self.eventTypes = eventTypes
        _title = State(initialValue: event.title)
        _startDraft = State(initialValue: DateTimeDraft(month: event.month, day: event.startDay, hour: EditEventSheet.hour(from: event.startTime) ?? 9, minute: EditEventSheet.minute(from: event.startTime) ?? 0))
        _endDraft = State(initialValue: DateTimeDraft(month: event.month, day: event.endDay, hour: EditEventSheet.hour(from: event.endTime) ?? 10, minute: EditEventSheet.minute(from: event.endTime) ?? 0))
        _selectedTypeName = State(initialValue: event.typeName)
        _notes = State(initialValue: event.notes)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                TARSSectionHeader(title: "Edit Event", subtitle: "Runtime calendar edit")
                TARSCard {
                    VStack(alignment: .leading, spacing: 12) {
                        field("Title", text: $title)
                        DateTimeRow(title: "Start", value: startDraft.displayText) { showingStartPicker = true }
                        DateTimeRow(title: "End", value: endDraft.displayText) { showingEndPicker = true }
                        EventTypeSelector(types: eventTypes, selectedTypeName: $selectedTypeName)
                        TextEditor(text: $notes)
                            .frame(minHeight: 88)
                            .scrollContentBackground(.hidden)
                            .foregroundStyle(TARSUI.ColorToken.white)
                            .padding(10)
                            .background(TARSUI.ColorToken.surface3)
                            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                            .overlay(alignment: .topLeading) {
                                if notes.isEmpty {
                                    Text("Notes / Extra info")
                                        .font(.system(size: 13, weight: .medium))
                                        .foregroundStyle(TARSUI.ColorToken.dimGray)
                                        .padding(.horizontal, 16)
                                        .padding(.vertical, 18)
                                }
                            }
                        HStack(spacing: 10) {
                            Button("Save Changes") { saveChanges() }
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundStyle(TARSUI.ColorToken.black)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 9)
                                .background(TARSUI.ColorToken.silver)
                                .clipShape(Capsule())
                                .buttonStyle(.plain)
                            Button("Delete Event") { deleteEvent() }
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundStyle(TARSUI.ColorToken.mutedRed)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 9)
                                .background(TARSUI.ColorToken.surface3)
                                .clipShape(Capsule())
                                .buttonStyle(.plain)
                        }
                    }
                }
            }
            .padding(18)
        }
        .background(TARSUI.ColorToken.black.ignoresSafeArea())
        .sheet(isPresented: $showingStartPicker) {
            DateTimePickerSheet(title: "Start", draft: $startDraft)
                .presentationDetents([.medium])
                .presentationDragIndicator(.visible)
        }
        .sheet(isPresented: $showingEndPicker) {
            DateTimePickerSheet(title: "End", draft: $endDraft)
                .presentationDetents([.medium])
                .presentationDragIndicator(.visible)
        }
    }

    private func field(_ placeholder: String, text: Binding<String>) -> some View {
        TextField(placeholder, text: text)
            .textFieldStyle(.plain)
            .padding(12)
            .foregroundStyle(TARSUI.ColorToken.white)
            .background(TARSUI.ColorToken.surface3)
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    private func saveChanges() {
        guard !title.isEmpty else { return }
        let type = eventTypes.first { $0.name == selectedTypeName } ?? CalendarEventType.defaults[0]
        let startDay = startDraft.day
        let endDay = startDraft.month == endDraft.month ? Swift.max(startDay, endDraft.day) : endDraft.day
        let updated = CalendarEvent(
            id: event.id,
            title: title,
            startDay: startDay,
            endDay: endDay,
            month: startDraft.month,
            year: event.year,
            startTime: startDraft.timeText,
            endTime: endDraft.timeText,
            typeName: type.name,
            color: type.color,
            icon: type.icon,
            notes: notes,
            linkedTaskTitles: event.linkedTaskTitles
        )
        if let index = events.firstIndex(where: { $0.id == event.id }) {
            events[index] = updated
        }
        dismiss()
    }

    private func deleteEvent() {
        events.removeAll { $0.id == event.id }
        dismiss()
    }

    private static func hour(from value: String?) -> Int? {
        guard let value else { return nil }
        return Int(value.prefix(2))
    }

    private static func minute(from value: String?) -> Int? {
        guard let value else { return nil }
        return Int(value.suffix(2))
    }
}

struct DateTimeRow: View {
    let title: String
    let value: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 3) {
                    Text(title)
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(TARSUI.ColorToken.dimGray)
                    Text(value)
                        .font(.system(size: 15, weight: .semibold, design: .rounded))
                        .foregroundStyle(TARSUI.ColorToken.white)
                        .monospacedDigit()
                }
                Spacer()
                Image(systemName: "calendar.badge.clock")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(TARSUI.ColorToken.silver)
            }
            .padding(12)
            .background(TARSUI.ColorToken.surface3)
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
        .buttonStyle(.plain)
    }
}

struct DateTimePickerSheet: View {
    @Environment(\.dismiss) private var dismiss
    let title: String
    @Binding var draft: DateTimeDraft
    @State private var selectedMonthIndex: Int
    @State private var selectedDayIndex: Int
    @State private var selectedHourIndex: Int
    @State private var selectedMinuteIndex: Int

    private let repeatCount = 5
    private let middleRepeat = 2
    private let pickerYear = 2026
    private let monthColumnWidth: CGFloat = 92
    private let dayColumnWidth: CGFloat = 64
    private let hourColumnWidth: CGFloat = 64
    private let minuteColumnWidth: CGFloat = 72

    init(title: String, draft: Binding<DateTimeDraft>) {
        self.title = title
        self._draft = draft
        let value = draft.wrappedValue
        let initialDayCount = DateTimePickerSheet.daysInMonth(month: value.month, year: 2026)
        _selectedMonthIndex = State(initialValue: 2 * 12 + Swift.max(0, value.month - 1))
        _selectedDayIndex = State(initialValue: 2 * initialDayCount + Swift.max(0, Swift.min(value.day, initialDayCount) - 1))
        _selectedHourIndex = State(initialValue: 2 * 24 + value.hour)
        _selectedMinuteIndex = State(initialValue: 2 * 60 + value.minute)
    }

    var body: some View {
        VStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    TARSSectionHeader(title: title, subtitle: draft.displayText)
                    Spacer()
                    Button("Done") { dismiss() }
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(TARSUI.ColorToken.silver)
                        .buttonStyle(.plain)
                }
                wheelPickerArea
                // Future: recenter extended wheel indices after selection if needed.
            }
            .padding(16)
            .background(TARSUI.ColorToken.surface2.opacity(0.92))
            .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).stroke(TARSUI.ColorToken.dimGray.opacity(0.35), lineWidth: 1))
        }
        .padding(16)
        .background(Color.clear)
        .onAppear { recenterIndicesFromDraft() }
        .onChange(of: selectedMonthIndex) { _, _ in updateMonthFromIndex() }
        .onChange(of: selectedDayIndex) { _, _ in updateDayFromIndex() }
        .onChange(of: selectedHourIndex) { _, _ in draft.hour = cyclicValue(selectedHourIndex, count: 24) }
        .onChange(of: selectedMinuteIndex) { _, _ in draft.minute = cyclicValue(selectedMinuteIndex, count: 60) }
    }

    private var wheelPickerArea: some View {
        VStack(spacing: 6) {
            HStack(spacing: 8) {
                wheelLabel("Month", width: monthColumnWidth)
                wheelLabel("Day", width: dayColumnWidth)
                wheelLabel("Hour", width: hourColumnWidth)
                wheelLabel("Minute", width: minuteColumnWidth)
            }
            ZStack {
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(TARSUI.ColorToken.silver.opacity(0.08))
                    .frame(maxWidth: .infinity)
                    .frame(height: 36)
                HStack(alignment: .center, spacing: 8) {
                    monthPicker
                    dayPicker
                    hourPicker
                    minutePicker
                }
                .frame(maxWidth: .infinity)
                .frame(height: 172)
                .clipped()
            }
            .frame(height: 172)
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 8)
        .padding(.vertical, 10)
        .background(TARSUI.ColorToken.surface3.opacity(0.72))
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(TARSUI.ColorToken.dimGray.opacity(0.22), lineWidth: 1))
    }

    private var monthPicker: some View {
        Picker("Month", selection: $selectedMonthIndex) {
            ForEach(monthIndices, id: \.self) { index in
                Text(String(MonthInfo.name(for: monthValue(for: index)).prefix(3))).tag(index)
            }
        }
        .pickerStyle(.wheel)
        .labelsHidden()
        .frame(width: monthColumnWidth)
    }

    private var dayPicker: some View {
        Picker("Day", selection: $selectedDayIndex) {
            ForEach(dayIndices, id: \.self) { index in
                Text("\(dayValue(for: index))").tag(index)
            }
        }
        .pickerStyle(.wheel)
        .labelsHidden()
        .frame(width: dayColumnWidth)
    }

    private var hourPicker: some View {
        Picker("Hour", selection: $selectedHourIndex) {
            ForEach(hourIndices, id: \.self) { index in
                Text(String(format: "%02d", cyclicValue(index, count: 24))).tag(index)
            }
        }
        .pickerStyle(.wheel)
        .labelsHidden()
        .frame(width: hourColumnWidth)
    }

    private var minutePicker: some View {
        Picker("Minute", selection: $selectedMinuteIndex) {
            ForEach(minuteIndices, id: \.self) { index in
                Text(String(format: "%02d", cyclicValue(index, count: 60))).tag(index)
            }
        }
        .pickerStyle(.wheel)
        .labelsHidden()
        .frame(width: minuteColumnWidth)
    }

    private var monthIndices: [Int] { Array(0..<(12 * repeatCount)) }
    private var dayIndices: [Int] { Array(0..<(currentDayCount * repeatCount)) }
    private var hourIndices: [Int] { Array(0..<(24 * repeatCount)) }
    private var minuteIndices: [Int] { Array(0..<(60 * repeatCount)) }
    private var currentDayCount: Int { Self.daysInMonth(month: draft.month, year: pickerYear) }

    private func wheelLabel(_ title: String, width: CGFloat) -> some View {
        Text(title)
            .font(.system(size: 10, weight: .semibold))
            .foregroundStyle(TARSUI.ColorToken.dimGray)
            .lineLimit(1)
            .frame(width: width)
    }

    private func recenterIndicesFromDraft() {
        let dayCount = Self.daysInMonth(month: draft.month, year: pickerYear)
        let day = Swift.min(draft.day, dayCount)
        draft.day = day
        selectedMonthIndex = middleRepeat * 12 + Swift.max(0, draft.month - 1)
        selectedDayIndex = middleRepeat * dayCount + Swift.max(0, day - 1)
        selectedHourIndex = middleRepeat * 24 + draft.hour
        selectedMinuteIndex = middleRepeat * 60 + draft.minute
    }

    private func updateMonthFromIndex() {
        let newMonth = monthValue(for: selectedMonthIndex)
        let newMaxDay = Self.daysInMonth(month: newMonth, year: pickerYear)
        let newDay = Swift.min(draft.day, newMaxDay)
        draft.month = newMonth
        draft.day = newDay
        selectedDayIndex = middleRepeat * newMaxDay + Swift.max(0, newDay - 1)
    }

    private func updateDayFromIndex() {
        draft.day = dayValue(for: selectedDayIndex)
    }

    private func monthValue(for index: Int) -> Int {
        cyclicValue(index, count: 12) + 1
    }

    private func dayValue(for index: Int) -> Int {
        cyclicValue(index, count: currentDayCount) + 1
    }

    private func cyclicValue(_ index: Int, count: Int) -> Int {
        ((index % count) + count) % count
    }

    private static func daysInMonth(month: Int, year: Int) -> Int {
        switch month {
        case 1, 3, 5, 7, 8, 10, 12: return 31
        case 4, 6, 9, 11: return 30
        case 2: return isLeapYear(year) ? 29 : 28
        default: return 30
        }
    }

    private static func isLeapYear(_ year: Int) -> Bool {
        (year % 4 == 0 && year % 100 != 0) || year % 400 == 0
    }
}

struct EventTypeSelector: View {
    let types: [CalendarEventType]
    @Binding var selectedTypeName: String

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(types) { type in
                    Button { selectedTypeName = type.name } label: {
                        HStack(spacing: 6) {
                            Image(systemName: type.icon)
                            Text(type.name)
                        }
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(selectedTypeName == type.name ? TARSUI.ColorToken.black : TARSUI.ColorToken.silver)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(selectedTypeName == type.name ? TARSUI.ColorToken.silver : TARSUI.ColorToken.surface3)
                        .clipShape(Capsule())
                    }.buttonStyle(.plain)
                }
            }
        }
    }
}

struct EventTypeFilterSheet: View {
    @Binding var eventTypes: [CalendarEventType]
    @Binding var activeTypeFilter: CalendarEventType?
    @State private var showingAddType = false
    @State private var typeName = ""
    @State private var selectedColor: CalendarEventColor = .blue

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                TARSSectionHeader(title: "Event Types", subtitle: "Filter and runtime type setup")
                TARSCard {
                    VStack(alignment: .leading, spacing: 12) {
                        filterButton(title: "All", type: nil)
                        ForEach(eventTypes) { type in
                            filterButton(title: type.name, type: type)
                        }
                        Button { showingAddType.toggle() } label: {
                            Label("Add Type", systemImage: "plus")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundStyle(TARSUI.ColorToken.silver)
                        }.buttonStyle(.plain)
                        if showingAddType {
                            VStack(alignment: .leading, spacing: 10) {
                                field("Type name", text: $typeName)
                                ColorTypeSelector(selection: $selectedColor)
                                Button("Add") { addType() }
                                    .font(.system(size: 13, weight: .semibold))
                                    .foregroundStyle(TARSUI.ColorToken.black)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 8)
                                    .background(TARSUI.ColorToken.silver)
                                    .clipShape(Capsule())
                                    .buttonStyle(.plain)
                            }
                        }
                    }
                }
            }.padding(18)
        }
        .background(TARSUI.ColorToken.black.ignoresSafeArea())
    }

    private func filterButton(title: String, type: CalendarEventType?) -> some View {
        Button { activeTypeFilter = type } label: {
            HStack(spacing: 10) {
                Circle().fill(type?.color.foreground ?? TARSUI.ColorToken.silver).frame(width: 12, height: 12)
                Text(title).font(.system(size: 14, weight: .semibold)).foregroundStyle(TARSUI.ColorToken.white)
                Spacer()
                if activeTypeFilter == type { Image(systemName: "checkmark").foregroundStyle(TARSUI.ColorToken.silver) }
            }
        }.buttonStyle(.plain)
    }

    private func field(_ placeholder: String, text: Binding<String>) -> some View {
        TextField(placeholder, text: text)
            .textFieldStyle(.plain)
            .padding(12)
            .foregroundStyle(TARSUI.ColorToken.white)
            .background(TARSUI.ColorToken.surface3)
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    private func addType() {
        guard !typeName.isEmpty else { return }
        let newType = CalendarEventType(id: UUID(), name: typeName, color: selectedColor, icon: defaultIcon(for: selectedColor))
        eventTypes.append(newType)
        activeTypeFilter = newType
        typeName = ""
        showingAddType = false
    }

    private func defaultIcon(for color: CalendarEventColor) -> String {
        switch color {
        case .blue: return "book"
        case .green: return "gearshape"
        case .amber: return "hourglass"
        case .purple: return "star.circle"
        case .gray: return "calendar.circle"
        case .red: return "exclamationmark.triangle"
        }
    }
}

struct ColorTypeSelector: View {
    @Binding var selection: CalendarEventColor

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(CalendarEventColor.allCases, id: \.self) { color in
                    Button { selection = color } label: {
                        HStack(spacing: 6) {
                            Circle().fill(color.foreground).frame(width: 10, height: 10)
                            Text(color.label)
                        }
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(selection == color ? TARSUI.ColorToken.black : TARSUI.ColorToken.silver)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(selection == color ? TARSUI.ColorToken.silver : TARSUI.ColorToken.surface3)
                        .clipShape(Capsule())
                    }.buttonStyle(.plain)
                }
            }
        }
    }
}

struct CalendarSearchSheet: View {
    @State private var query = ""
    let onPickDay: (CalendarDay) -> Void
    private let results = [
        ("C++", CalendarDay(day: 10, month: 6, year: 2026, isCurrentMonth: true)),
        ("Python", CalendarDay(day: 12, month: 6, year: 2026, isCurrentMonth: true)),
        ("Забираем диплом Технологии", CalendarDay(day: 9, month: 6, year: 2026, isCurrentMonth: true))
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            TARSSectionHeader(title: "Search", subtitle: "Mock calendar search")
            TextField("Search events", text: $query)
                .textFieldStyle(.plain)
                .padding(12)
                .foregroundStyle(TARSUI.ColorToken.white)
                .background(TARSUI.ColorToken.surface3)
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            TARSCard {
                VStack(spacing: 12) {
                    ForEach(Array(results.indices), id: \.self) { index in
                        Button { onPickDay(results[index].1) } label: {
                            HStack {
                                Text(results[index].0).foregroundStyle(TARSUI.ColorToken.white)
                                Spacer()
                                Text("Jun \(results[index].1.day)").foregroundStyle(TARSUI.ColorToken.dimGray)
                            }.font(.system(size: 14, weight: .semibold))
                        }.buttonStyle(.plain)
                    }
                }
            }
            Spacer()
        }
        .padding(18)
        .background(TARSUI.ColorToken.black.ignoresSafeArea())
    }
}

struct CalendarArchiveSheet: View {
    let events: [CalendarEvent]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                TARSSectionHeader(title: "Calendar Archive", subtitle: "Archive/List mock")
                ListSection(title: "Upcoming", items: events.prefix(6).map { $0.title })
                ListSection(title: "Completed", items: ["C++", "Python", "Русский доп"])
                ListSection(title: "Archived", items: ["May planning", "Old product review"])
            }.padding(18)
        }
        .background(TARSUI.ColorToken.black.ignoresSafeArea())
    }
}

struct ListSection: View {
    let title: String
    let items: [String]

    var body: some View {
        TARSCard {
            VStack(alignment: .leading, spacing: 10) {
                Text(title).font(.headline).foregroundStyle(TARSUI.ColorToken.white)
                ForEach(items, id: \.self) { item in
                    Text(item).font(.system(size: 13, weight: .medium)).foregroundStyle(TARSUI.ColorToken.silver).lineLimit(1)
                }
            }
        }
    }
}

struct TARSCard<Content: View>: View {
    let content: Content
    init(@ViewBuilder content: () -> Content) { self.content = content() }
    var body: some View {
        content
            .padding(TARSUI.padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(TARSUI.ColorToken.surface1)
            .clipShape(RoundedRectangle(cornerRadius: TARSUI.radius, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: TARSUI.radius, style: .continuous).stroke(TARSUI.ColorToken.dimGray.opacity(0.30), lineWidth: 1))
    }
}

struct TARSSectionHeader: View {
    let title: String
    let subtitle: String

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title).font(.system(size: 19, weight: .semibold)).foregroundStyle(TARSUI.ColorToken.white)
            if !subtitle.isEmpty {
                Text(subtitle).font(.system(size: 13, weight: .medium)).foregroundStyle(TARSUI.ColorToken.dimGray)
            }
        }
    }
}

extension CalendarEvent {
    static let mockEvents: [CalendarEvent] = [
        CalendarEvent(id: UUID(), title: "C++", startDay: 3, endDay: 3, month: 6, year: 2026, startTime: "09:00", endTime: "10:00", typeName: "Study", color: .blue, icon: "book", notes: "Study block", linkedTaskTitles: []),
        CalendarEvent(id: UUID(), title: "Python", startDay: 5, endDay: 5, month: 6, year: 2026, startTime: "10:00", endTime: "11:00", typeName: "Study", color: .green, icon: "terminal", notes: "Study block", linkedTaskTitles: []),
        CalendarEvent(id: UUID(), title: "Информ", startDay: 6, endDay: 6, month: 6, year: 2026, startTime: "12:00", endTime: "13:00", typeName: "Study", color: .purple, icon: "desktopcomputer", notes: "Study block", linkedTaskTitles: []),
        CalendarEvent(id: UUID(), title: "Русский доп", startDay: 8, endDay: 8, month: 6, year: 2026, startTime: "14:00", endTime: "15:00", typeName: "Study", color: .gray, icon: "text.book.closed", notes: "Study block", linkedTaskTitles: []),
        CalendarEvent(id: UUID(), title: "Техна", startDay: 9, endDay: 9, month: 6, year: 2026, startTime: "10:00", endTime: "11:00", typeName: "Deadline", color: .red, icon: "exclamationmark.triangle", notes: "Deadline block", linkedTaskTitles: []),
        CalendarEvent(id: UUID(), title: "День", startDay: 13, endDay: 13, month: 6, year: 2026, startTime: nil, endTime: nil, typeName: "Personal", color: .green, icon: "star.circle", notes: "All-day personal marker", linkedTaskTitles: []),
        CalendarEvent(id: UUID(), title: "Диплом технологии", startDay: 9, endDay: 18, month: 6, year: 2026, startTime: nil, endTime: nil, typeName: "Deadline", color: .amber, icon: "hourglass", notes: "Multi-day deadline", linkedTaskTitles: []),
        CalendarEvent(id: UUID(), title: "Product review", startDay: 11, endDay: 11, month: 6, year: 2026, startTime: "10:00", endTime: "11:00", typeName: "Work", color: .blue, icon: "doc.text.magnifyingglass", notes: "Work review", linkedTaskTitles: []),
        CalendarEvent(id: UUID(), title: "Files import audit", startDay: 11, endDay: 11, month: 6, year: 2026, startTime: "10:00", endTime: "12:00", typeName: "System", color: .red, icon: "folder.badge.gearshape", notes: "System audit", linkedTaskTitles: []),
        CalendarEvent(id: UUID(), title: "Database Audit", startDay: 17, endDay: 24, month: 6, year: 2026, startTime: nil, endTime: nil, typeName: "System", color: .gray, icon: "externaldrive", notes: "Multi-day system audit", linkedTaskTitles: []),
        CalendarEvent(id: UUID(), title: "Files Cleanup", startDay: 18, endDay: 18, month: 6, year: 2026, startTime: "08:00", endTime: "09:00", typeName: "System", color: .gray, icon: "folder", notes: "System cleanup", linkedTaskTitles: []),
        CalendarEvent(id: UUID(), title: "Tasks Review", startDay: 18, endDay: 18, month: 6, year: 2026, startTime: "17:00", endTime: "18:00", typeName: "Work", color: .green, icon: "checklist", notes: "Work review", linkedTaskTitles: []),
        CalendarEvent(id: UUID(), title: "Tracking Review", startDay: 24, endDay: 24, month: 6, year: 2026, startTime: "17:00", endTime: "19:00", typeName: "Personal", color: .green, icon: "chart.line.uptrend.xyaxis", notes: "Personal tracking review", linkedTaskTitles: []),
        CalendarEvent(id: UUID(), title: "May planning", startDay: 22, endDay: 22, month: 5, year: 2026, startTime: "11:00", endTime: "12:00", typeName: "Preparation", color: .gray, icon: "calendar.circle", notes: "Previous month", linkedTaskTitles: []),
        CalendarEvent(id: UUID(), title: "July kickoff", startDay: 6, endDay: 6, month: 7, year: 2026, startTime: "10:00", endTime: "11:00", typeName: "System", color: .green, icon: "gearshape", notes: "Next month", linkedTaskTitles: [])
    ]
}

extension Array {
    func chunked(into size: Int) -> [[Element]] {
        guard size > 0 else { return [] }
        var result: [[Element]] = []
        var index = 0
        while index < count {
            let end = Swift.min(index + size, count)
            result.append(Array(self[index..<end]))
            index += size
        }
        return result
    }
}

extension Color {
    init(hex: String) {
        let value = UInt64(hex.hasPrefix("#") ? String(hex.dropFirst()) : hex, radix: 16) ?? 0
        self.init(.sRGB, red: Double((value >> 16) & 255) / 255, green: Double((value >> 8) & 255) / 255, blue: Double(value & 255) / 255, opacity: 1)
    }
}
