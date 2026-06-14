import SwiftUI

@main
struct DeadlinePrototypeApp: App {
    var body: some Scene {
        WindowGroup {
            DeadlineRootView()
        }
    }
}

enum TARSUI {
    enum ColorToken {
        static let black = Color(hex: "#000000")
        static let white = Color(hex: "#F4F4F4")
        static let silver = Color(hex: "#C0C0C0")
        static let dimGray = Color(hex: "#696969")
        static let surface1 = Color(hex: "#111111")
        static let surface2 = Color(hex: "#1A1A1A")
        static let surface3 = Color(hex: "#222222")
        static let surface4 = Color(hex: "#2A2A2A")
        static let surface5 = Color(hex: "#333333")
        static let green = Color(hex: "#6AAE75")
        static let amber = Color(hex: "#D4A84F")
        static let red = Color(hex: "#D56A6A")
        static let purple = Color(hex: "#9B7AD8")
        static let blueGray = Color(hex: "#7FA6C8")
    }

    static let spacing: CGFloat = 16
    static let smallSpacing: CGFloat = 8
    static let padding: CGFloat = 18
    static let radius: CGFloat = 22
    static let cardRadius: CGFloat = 20
    static let chipRadius: CGFloat = 14
    static let progressBarHeight: CGFloat = 8
    static let cardSpacing: CGFloat = 12
}

enum DeadlineUrgency: String, CaseIterable, Hashable {
    case low = "Low"
    case medium = "Medium"
    case high = "High"
    case critical = "Critical"

    var rank: Int {
        switch self {
        case .critical: return 0
        case .high: return 1
        case .medium: return 2
        case .low: return 3
        }
    }

    var color: Color {
        switch self {
        case .low: return TARSUI.ColorToken.green
        case .medium: return TARSUI.ColorToken.blueGray
        case .high: return TARSUI.ColorToken.amber
        case .critical: return TARSUI.ColorToken.red
        }
    }
}

enum DeadlineEventType: String, CaseIterable, Hashable {
    case study = "Study"
    case exam = "Exam"
    case project = "Project"
    case system = "System"
    case roadmap = "Roadmap"
    case personal = "Personal"
    case document = "Document"

    var icon: String {
        switch self {
        case .study: return "book.closed"
        case .exam: return "checkmark.seal"
        case .project: return "folder"
        case .system: return "gearshape"
        case .roadmap: return "map"
        case .personal: return "person.crop.circle"
        case .document: return "doc.text"
        }
    }

    var tint: Color {
        switch self {
        case .study: return TARSUI.ColorToken.blueGray
        case .exam: return TARSUI.ColorToken.red
        case .project: return TARSUI.ColorToken.amber
        case .system: return TARSUI.ColorToken.dimGray
        case .roadmap: return TARSUI.ColorToken.purple
        case .personal: return TARSUI.ColorToken.green
        case .document: return TARSUI.ColorToken.silver
        }
    }
}

struct DeadlineItem: Identifiable, Hashable {
    let id: UUID
    var title: String
    var subtitle: String
    var startDate: String
    var endDate: String
    var optionalTime: String?
    var startTime: String?
    var endTime: String?
    var remainingText: String
    var progress: Double
    var urgency: DeadlineUrgency
    var eventType: DeadlineEventType
    var colorName: String
    var linkedCalendarEvent: String
    var notes: String
}

struct DeadlineDateDraft: Hashable {
    var month: Int
    var day: Int
    var year: Int
    var hour: Int
    var minute: Int

    var dateText: String { "\(MonthInfo.shortName(for: month)) \(String(format: "%02d", day))" }
    var timeText: String { String(format: "%02d:%02d", hour, minute) }

    func displayText(includeTime: Bool) -> String {
        includeTime ? "\(dateText) · \(timeText)" : dateText
    }
}

struct MonthInfo {
    static func shortName(for month: Int) -> String {
        ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"][max(1, min(month, 12)) - 1]
    }

    static func daysInMonth(month: Int, year: Int) -> Int {
        switch month {
        case 1, 3, 5, 7, 8, 10, 12: return 31
        case 4, 6, 9, 11: return 30
        case 2: return isLeapYear(year) ? 29 : 28
        default: return 30
        }
    }

    static func isLeapYear(_ year: Int) -> Bool {
        (year % 4 == 0 && year % 100 != 0) || year % 400 == 0
    }
}

struct DeadlineRootView: View {
    @State private var deadlines: [DeadlineItem] = DeadlineItem.mockData
    @State private var selectedDeadline: DeadlineItem?
    @State private var editingDeadline: DeadlineItem?
    @State private var showingAddDeadline = false
    @State private var showingArchive = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: TARSUI.spacing) {
                    topBar
                    summaryCounters
                    deadlineSections
                }
                .padding(TARSUI.padding)
                .frame(maxWidth: 920)
                .frame(maxWidth: .infinity, alignment: .center)
            }
            .background(TARSUI.ColorToken.black.ignoresSafeArea())
            .navigationBarHidden(true)
        }
        .sheet(item: $selectedDeadline) { deadline in
            DeadlineDetailSheet(deadline: deadline)
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
        }
        .sheet(item: $editingDeadline) { deadline in
            EditDeadlineSheet(deadline: deadline, deadlines: $deadlines)
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
        }
        .sheet(isPresented: $showingAddDeadline) {
            AddDeadlineSheet(deadlines: $deadlines)
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
        }
        .sheet(isPresented: $showingArchive) {
            ArchiveDeadlinesSheet(items: completedItems)
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
        }
    }

    private var topBar: some View {
        HStack(spacing: 12) {
            Text("Deadline")
                .font(.system(size: 34, weight: .semibold, design: .rounded))
                .foregroundStyle(TARSUI.ColorToken.white)
            Spacer()
            Button { showingArchive = true } label: {
                headerIcon("archivebox")
            }
            .buttonStyle(.plain)
            Button { showingAddDeadline = true } label: {
                headerIcon("plus")
            }
            .buttonStyle(.plain)
        }
    }

    private func headerIcon(_ name: String) -> some View {
        Image(systemName: name)
            .font(.system(size: 17, weight: .semibold))
            .foregroundStyle(TARSUI.ColorToken.black)
            .frame(width: 40, height: 40)
            .background(TARSUI.ColorToken.silver)
            .clipShape(Circle())
    }

    private var summaryCounters: some View {
        HStack(spacing: 8) {
            CounterDot(value: criticalCount, tint: TARSUI.ColorToken.red)
            CounterDot(value: highCount, tint: TARSUI.ColorToken.amber)
            CounterDot(value: mediumCount, tint: TARSUI.ColorToken.blueGray)
            CounterDot(value: greenCount, tint: TARSUI.ColorToken.green)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var deadlineSections: some View {
        VStack(alignment: .leading, spacing: TARSUI.spacing) {
            DeadlineSection(title: "Critical", items: criticalItems, onSelect: selectDeadline, onEdit: editDeadline)
            DeadlineSection(title: "High", items: highItems, onSelect: selectDeadline, onEdit: editDeadline)
            DeadlineSection(title: "Medium", items: mediumItems, onSelect: selectDeadline, onEdit: editDeadline)
            DeadlineSection(title: "Low", items: lowItems, onSelect: selectDeadline, onEdit: editDeadline)
        }
    }

    private var activeItems: [DeadlineItem] { sortedActive(deadlines.filter { $0.progress < 1.0 }) }
    private var completedItems: [DeadlineItem] { deadlines.filter { $0.progress >= 1.0 } }
    private var criticalItems: [DeadlineItem] { activeItems.filter { $0.urgency == .critical } }
    private var highItems: [DeadlineItem] { activeItems.filter { $0.urgency == .high } }
    private var mediumItems: [DeadlineItem] { activeItems.filter { $0.urgency == .medium } }
    private var lowItems: [DeadlineItem] { activeItems.filter { $0.urgency == .low } }

    private var criticalCount: Int { criticalItems.count }
    private var highCount: Int { highItems.count }
    private var mediumCount: Int { mediumItems.count }
    private var greenCount: Int { lowItems.count + completedItems.count }

    private func sortedActive(_ items: [DeadlineItem]) -> [DeadlineItem] {
        items.sorted { left, right in
            if left.urgency.rank != right.urgency.rank { return left.urgency.rank < right.urgency.rank }
            return left.endDate < right.endDate
        }
    }

    private func selectDeadline(_ deadline: DeadlineItem) {
        selectedDeadline = deadline
    }

    private func editDeadline(_ deadline: DeadlineItem) {
        selectedDeadline = nil
        editingDeadline = deadline
    }
}

struct DeadlineSection: View {
    let title: String
    let items: [DeadlineItem]
    let onSelect: (DeadlineItem) -> Void
    let onEdit: (DeadlineItem) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: TARSUI.cardSpacing) {
            HStack {
                Text(title)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(TARSUI.ColorToken.silver)
                Spacer()
                Text("\(items.count)")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(TARSUI.ColorToken.dimGray)
            }
            if items.isEmpty {
                EmptySectionRow()
            } else {
                ForEach(items) { item in
                    DeadlineCard(deadline: item, action: { onSelect(item) }, onEdit: { onEdit(item) })
                }
            }
        }
    }
}

struct DeadlineCard: View {
    let deadline: DeadlineItem
    let action: () -> Void
    let onEdit: () -> Void
    @State private var animatedProgress = 0.0

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 10) {
                HStack(alignment: .top, spacing: 10) {
                    Text(deadline.title)
                        .font(.system(size: 17, weight: .semibold, design: .rounded))
                        .foregroundStyle(TARSUI.ColorToken.white)
                        .lineLimit(1)
                    Spacer(minLength: 8)
                    UrgencyPill(urgency: deadline.urgency)
                }
                HStack(spacing: 10) {
                    Text(formattedStart(deadline))
                        .font(.system(size: 12, weight: .semibold, design: .rounded))
                        .foregroundStyle(TARSUI.ColorToken.silver)
                        .lineLimit(1)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    Spacer(minLength: 8)
                    Text(formattedEnd(deadline))
                        .font(.system(size: 12, weight: .semibold, design: .rounded))
                        .foregroundStyle(TARSUI.ColorToken.silver)
                        .lineLimit(1)
                        .frame(maxWidth: .infinity, alignment: .trailing)
                }
                ProgressLine(progress: animatedProgress, tint: deadline.urgency.color)
                    .frame(maxWidth: .infinity)
                HStack {
                    Text(progressPercentText(deadline.progress))
                        .font(.system(size: 11, weight: .semibold, design: .rounded))
                        .foregroundStyle(TARSUI.ColorToken.dimGray)
                        .monospacedDigit()
                    Spacer()
                    Text(deadline.remainingText)
                        .font(.system(size: 11, weight: .semibold, design: .rounded))
                        .foregroundStyle(TARSUI.ColorToken.dimGray)
                        .monospacedDigit()
                }
            }
            .padding(16)
            .background(TARSUI.ColorToken.surface2)
            .clipShape(RoundedRectangle(cornerRadius: TARSUI.cardRadius, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: TARSUI.cardRadius, style: .continuous).stroke(TARSUI.ColorToken.dimGray.opacity(0.28), lineWidth: 1))
        }
        .buttonStyle(.plain)
        .contentShape(Rectangle())
        .onTapGesture(count: 2) { onEdit() }
        .onAppear {
            animatedProgress = 0
            withAnimation(.easeOut(duration: 0.8)) {
                animatedProgress = min(max(deadline.progress, 0), 1)
            }
        }
    }
}

private func formattedStart(_ item: DeadlineItem) -> String {
    guard let time = item.startTime else { return item.startDate }
    return "\(item.startDate) · \(time)"
}

private func formattedEnd(_ item: DeadlineItem) -> String {
    guard let time = item.endTime else { return item.endDate }
    return "\(item.endDate) · \(time)"
}

private func progressPercentText(_ progress: Double) -> String {
    "\(Int(progress * 100))%"
}

struct DeadlineDetailSheet: View {
    let deadline: DeadlineItem

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                SheetHeader(title: deadline.title, subtitle: "Deadline detail")
                TARSCard {
                    VStack(alignment: .leading, spacing: 12) {
                        DetailRow(title: "Notes", value: deadline.notes)
                        DetailRow(title: "Start date", value: formattedStart(deadline))
                        DetailRow(title: "End date", value: formattedEnd(deadline))
                        DetailRow(title: "Optional time", value: deadline.optionalTime ?? "None")
                        DetailRow(title: "Urgency", value: deadline.urgency.rawValue)
                        DetailRow(title: "Event type", value: deadline.eventType.rawValue)
                        DetailRow(title: "Event color", value: deadline.colorName)
                        DetailRow(title: "Remaining", value: deadline.remainingText)
                        DetailRow(title: "Progress", value: progressPercentText(deadline.progress))
                    }
                }
                TARSCard {
                    VStack(alignment: .leading, spacing: 12) {
                        DetailRow(title: "Calendar sync", value: "planned")
                        DetailRow(title: "Linked event", value: deadline.linkedCalendarEvent)
                        DetailRow(title: "Source module", value: sourceModuleText)
                    }
                }
                TARSCard {
                    Text("Future sync: DeadlineItem will create or update Calendar range events. startDate/endDate map to CalendarEvent.startDay/endDay. Tasks and Roadmap may attach linked work items to this deadline.")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(TARSUI.ColorToken.dimGray)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .padding(TARSUI.padding)
        }
        .background(TARSUI.ColorToken.black.ignoresSafeArea())
    }

    private var daysLeftText: String {
        if deadline.progress >= 1 { return "Closed" }
        switch deadline.urgency {
        case .critical: return "1-2 days"
        case .high: return "This week"
        case .medium: return "Later"
        case .low: return "Stable"
        }
    }

    private var sourceModuleText: String {
        switch deadline.eventType {
        case .roadmap: return "Roadmap placeholder"
        case .study, .exam: return "Tasks / Study placeholder"
        case .system, .document: return "Files / System placeholder"
        case .project, .personal: return "Manual deadline shelf"
        }
    }
}


struct EditDeadlineSheet: View {
    @Environment(\.dismiss) private var dismiss
    let deadline: DeadlineItem
    @Binding var deadlines: [DeadlineItem]
    @State private var title: String
    @State private var notes: String
    @State private var startDraft: DeadlineDateDraft
    @State private var endDraft: DeadlineDateDraft
    @State private var exactTime: Bool
    @State private var eventType: DeadlineEventType
    @State private var urgency: DeadlineUrgency
    @State private var progressText: String
    @State private var remainingText: String
    @State private var showingStartPicker = false
    @State private var showingEndPicker = false
    @State private var showingEventTypePicker = false

    init(deadline: DeadlineItem, deadlines: Binding<[DeadlineItem]>) {
        self.deadline = deadline
        self._deadlines = deadlines
        self._title = State(initialValue: deadline.title)
        self._notes = State(initialValue: deadline.notes)
        self._startDraft = State(initialValue: Self.draft(from: deadline.startDate, time: deadline.startTime))
        self._endDraft = State(initialValue: Self.draft(from: deadline.endDate, time: deadline.endTime))
        self._exactTime = State(initialValue: deadline.startTime != nil || deadline.endTime != nil)
        self._eventType = State(initialValue: deadline.eventType)
        self._urgency = State(initialValue: deadline.urgency)
        self._progressText = State(initialValue: progressPercentText(deadline.progress).replacingOccurrences(of: "%", with: ""))
        self._remainingText = State(initialValue: deadline.remainingText)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                SheetHeader(title: "Edit Deadline", subtitle: "Runtime mock edit")
                TARSCard {
                    VStack(alignment: .leading, spacing: 12) {
                        field("Title", text: $title)
                        notesField
                        Toggle("Exact Time", isOn: $exactTime)
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(TARSUI.ColorToken.silver)
                            .tint(TARSUI.ColorToken.green)
                        DeadlineDateRow(title: "Start", value: startDraft.displayText(includeTime: exactTime)) { showingStartPicker = true }
                        DeadlineDateRow(title: "End", value: endDraft.displayText(includeTime: exactTime)) { showingEndPicker = true }
                        Button { showingEventTypePicker = true } label: {
                            HStack {
                                Text("Event Type")
                                    .font(.system(size: 13, weight: .semibold))
                                    .foregroundStyle(TARSUI.ColorToken.dimGray)
                                Spacer()
                                Circle().fill(eventType.tint).frame(width: 10, height: 10)
                                Text(eventType.rawValue)
                                    .font(.system(size: 13, weight: .semibold))
                                    .foregroundStyle(TARSUI.ColorToken.silver)
                            }
                            .padding(12)
                            .background(TARSUI.ColorToken.surface3)
                            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                        }
                        .buttonStyle(.plain)
                        pickerRow("Urgency") {
                            Picker("Urgency", selection: $urgency) {
                                ForEach(DeadlineUrgency.allCases, id: \.self) { item in
                                    Text(item.rawValue).tag(item)
                                }
                            }
                            .pickerStyle(.menu)
                            .tint(TARSUI.ColorToken.silver)
                        }
                        field("Progress percent", text: $progressText)
                        field("Remaining text", text: $remainingText)
                        HStack(spacing: 10) {
                            Button("Save Changes") { saveChanges() }
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundStyle(TARSUI.ColorToken.black)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 10)
                                .background(TARSUI.ColorToken.silver)
                                .clipShape(Capsule())
                                .buttonStyle(.plain)
                            Button("Delete Deadline") { deleteDeadline() }
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundStyle(TARSUI.ColorToken.red)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 10)
                                .background(TARSUI.ColorToken.surface3)
                                .clipShape(Capsule())
                                .buttonStyle(.plain)
                        }
                    }
                }
            }
            .padding(TARSUI.padding)
        }
        .background(TARSUI.ColorToken.black.ignoresSafeArea())
        .sheet(isPresented: $showingStartPicker) {
            DeadlineDatePickerSheet(title: "Start", draft: $startDraft, includeTime: exactTime)
                .presentationDetents([.height(exactTime ? 440 : 385), .large])
                .presentationDragIndicator(.visible)
        }
        .sheet(isPresented: $showingEndPicker) {
            DeadlineDatePickerSheet(title: "End", draft: $endDraft, includeTime: exactTime)
                .presentationDetents([.height(exactTime ? 440 : 385), .large])
                .presentationDragIndicator(.visible)
        }
        .sheet(isPresented: $showingEventTypePicker) {
            EventTypePickerSheet(selection: $eventType)
                .presentationDetents([.medium])
                .presentationDragIndicator(.visible)
        }
    }

    private var notesField: some View {
        TextEditor(text: $notes)
            .frame(minHeight: 104)
            .scrollContentBackground(.hidden)
            .foregroundStyle(TARSUI.ColorToken.white)
            .padding(10)
            .background(TARSUI.ColorToken.surface3)
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(alignment: .topLeading) {
                if notes.isEmpty {
                    Text("Notes")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(TARSUI.ColorToken.dimGray)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 18)
                }
            }
    }

    private func field(_ placeholder: String, text: Binding<String>) -> some View {
        TextField(placeholder, text: text)
            .textFieldStyle(.plain)
            .font(.system(size: 14, weight: .medium))
            .foregroundStyle(TARSUI.ColorToken.white)
            .padding(12)
            .background(TARSUI.ColorToken.surface3)
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    private func pickerRow<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        HStack {
            Text(title)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(TARSUI.ColorToken.dimGray)
            Spacer()
            content()
        }
        .padding(12)
        .background(TARSUI.ColorToken.surface3)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    private func saveChanges() {
        guard let index = deadlines.firstIndex(where: { $0.id == deadline.id }) else { return }
        let progressValue = min(max((Double(progressText) ?? deadline.progress * 100) / 100, 0), 0.99)
        deadlines[index].title = title.isEmpty ? deadline.title : title
        deadlines[index].notes = notes
        deadlines[index].startDate = startDraft.displayText(includeTime: false)
        deadlines[index].endDate = endDraft.displayText(includeTime: false)
        deadlines[index].optionalTime = exactTime ? "\(startDraft.timeText)-\(endDraft.timeText)" : nil
        deadlines[index].startTime = exactTime ? startDraft.timeText : nil
        deadlines[index].endTime = exactTime ? endDraft.timeText : nil
        deadlines[index].eventType = eventType
        deadlines[index].colorName = eventType.rawValue
        deadlines[index].urgency = urgency
        deadlines[index].progress = progressValue
        deadlines[index].remainingText = remainingText.isEmpty ? deadline.remainingText : remainingText
        dismiss()
    }

    private func deleteDeadline() {
        deadlines.removeAll { $0.id == deadline.id }
        dismiss()
    }

    private static func draft(from date: String, time: String?) -> DeadlineDateDraft {
        let parts = date.split(separator: " ")
        let month = parts.first.map { monthNumber(String($0)) } ?? 6
        let day = parts.dropFirst().first.flatMap { Int($0) } ?? 3
        let timeParts = (time ?? "09:00").split(separator: ":")
        let hour = timeParts.first.flatMap { Int($0) } ?? 9
        let minute = timeParts.dropFirst().first.flatMap { Int($0) } ?? 0
        return DeadlineDateDraft(month: month, day: day, year: 2026, hour: hour, minute: minute)
    }

    private static func monthNumber(_ shortName: String) -> Int {
        let names = ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"]
        return (names.firstIndex(of: shortName) ?? 5) + 1
    }
}

struct ArchiveDeadlinesSheet: View {
    let items: [DeadlineItem]
    private let analyticsItems = ArchivedDeadlineItem.mockData

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                SheetHeader(title: "Archive", subtitle: "Completed and closed deadlines")
                Text("Future analytics dataset")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(TARSUI.ColorToken.dimGray)
                ForEach(analyticsItems) { item in
                    ArchivedDeadlineCard(item: item)
                }
                if !items.isEmpty {
                    TARSCard {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Runtime completed")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundStyle(TARSUI.ColorToken.silver)
                            ForEach(items) { item in
                                DetailRow(title: item.title, value: item.endDate)
                            }
                        }
                    }
                }
            }
            .padding(TARSUI.padding)
        }
        .background(TARSUI.ColorToken.black.ignoresSafeArea())
    }
}

struct ArchivedDeadlineItem: Identifiable, Hashable {
    let id = UUID()
    var title: String
    var start: String
    var end: String
    var completedAt: String
    var resultStatus: String
    var timeDelta: String
    var completionSpeed: String
    var eventType: DeadlineEventType
    var colorName: String
    var aiNote: String
}

struct ArchivedDeadlineCard: View {
    let item: ArchivedDeadlineItem

    var body: some View {
        TARSCard {
            VStack(alignment: .leading, spacing: 10) {
                HStack(alignment: .top) {
                    Text(item.title)
                        .font(.system(size: 16, weight: .semibold, design: .rounded))
                        .foregroundStyle(TARSUI.ColorToken.white)
                    Spacer()
                    HStack(spacing: 5) {
                        Circle().fill(item.eventType.tint).frame(width: 8, height: 8)
                        Text(item.eventType.rawValue)
                    }
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(TARSUI.ColorToken.silver)
                }
                Text("\(item.start) → \(item.end)")
                    .font(.system(size: 13, weight: .semibold, design: .rounded))
                    .foregroundStyle(TARSUI.ColorToken.silver)
                    .lineLimit(1)
                DetailRow(title: "Completed", value: item.completedAt)
                DetailRow(title: "Result", value: "\(item.resultStatus) · \(item.timeDelta)")
                DetailRow(title: "Speed", value: item.completionSpeed)
                DetailRow(title: "Event color", value: item.colorName)
                DetailRow(title: "AI note", value: item.aiNote)
            }
        }
    }
}

// Future analytics:
// Archived deadlines become productivity dataset for AI analysis.
// The assistant will compare planned window, actual completion time,
// delay/early finish, event type and linked tasks.
extension ArchivedDeadlineItem {
    static let mockData: [ArchivedDeadlineItem] = [
        ArchivedDeadlineItem(title: "ЕГЭ информатика", start: "Jun 03 · 09:30", end: "Jun 19 · 18:45", completedAt: "Jun 18 · 12:10", resultStatus: "on time", timeDelta: "1d 6h left", completionSpeed: "finished in 92% of planned window", eventType: .exam, colorName: "red", aiNote: "future productivity analysis source"),
        ArchivedDeadlineItem(title: "IELTS writing block", start: "Jun 05 · 10:00", end: "Jun 12 · 18:30", completedAt: "Jun 12 · 15:00", resultStatus: "on time", timeDelta: "3h 30m left", completionSpeed: "finished in 98% of planned window", eventType: .study, colorName: "blue-gray", aiNote: "future writing cadence analysis"),
        ArchivedDeadlineItem(title: "Calendar prototype", start: "Jun 08", end: "Jun 18", completedAt: "Jun 17 · 21:40", resultStatus: "early", timeDelta: "1d 2h left", completionSpeed: "finished in 89% of planned window", eventType: .project, colorName: "amber", aiNote: "future UI delivery trend source"),
        ArchivedDeadlineItem(title: "Database draft", start: "Jun 11 · 14:00", end: "Jun 24 · 16:15", completedAt: "Jun 25 · 19:15", resultStatus: "late", timeDelta: "3h late", completionSpeed: "finished in 103% of planned window", eventType: .system, colorName: "gray", aiNote: "future dependency risk signal"),
        ArchivedDeadlineItem(title: "SeaNet protection", start: "Jun 15 · 09:00", end: "Jun 22 · 21:00", completedAt: "Jun 21 · 18:00", resultStatus: "early", timeDelta: "1d 3h left", completionSpeed: "finished in 84% of planned window", eventType: .project, colorName: "amber", aiNote: "future high-priority execution sample"),
        ArchivedDeadlineItem(title: "Weekly review", start: "Jun 10 · 20:00", end: "Jun 14 · 21:00", completedAt: "Jun 14 · 20:20", resultStatus: "on time", timeDelta: "40m left", completionSpeed: "finished in 99% of planned window", eventType: .personal, colorName: "green", aiNote: "future routine completion benchmark"),
        ArchivedDeadlineItem(title: "Documents cleanup", start: "Jun 20", end: "Jun 30", completedAt: "Jun 29 · 11:00", resultStatus: "early", timeDelta: "1d 13h left", completionSpeed: "finished in 86% of planned window", eventType: .document, colorName: "silver", aiNote: "future low-urgency backlog cleanup signal")
    ]
}

struct AddDeadlineSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var deadlines: [DeadlineItem]
    @State private var title = ""
    @State private var notes = ""
    @State private var startDraft = DeadlineDateDraft(month: 6, day: 3, year: 2026, hour: 9, minute: 0)
    @State private var endDraft = DeadlineDateDraft(month: 6, day: 12, year: 2026, hour: 18, minute: 30)
    @State private var exactTime = false
    @State private var eventType: DeadlineEventType = .project
    @State private var urgency: DeadlineUrgency = .medium
    @State private var showingStartPicker = false
    @State private var showingEndPicker = false
    @State private var showingEventTypePicker = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                SheetHeader(title: "Add Deadline", subtitle: "Runtime mock item")
                TARSCard {
                    VStack(alignment: .leading, spacing: 12) {
                        field("Title", text: $title)
                        notesField
                        Toggle("Exact time", isOn: $exactTime)
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(TARSUI.ColorToken.silver)
                            .tint(TARSUI.ColorToken.green)
                        DeadlineDateRow(title: "Start", value: startDraft.displayText(includeTime: exactTime)) { showingStartPicker = true }
                        DeadlineDateRow(title: "End", value: endDraft.displayText(includeTime: exactTime)) { showingEndPicker = true }
                        Button { showingEventTypePicker = true } label: {
                            HStack {
                                Text("Event type")
                                    .font(.system(size: 13, weight: .semibold))
                                    .foregroundStyle(TARSUI.ColorToken.dimGray)
                                Spacer()
                                Circle().fill(eventType.tint).frame(width: 10, height: 10)
                                Text(eventType.rawValue)
                                    .font(.system(size: 13, weight: .semibold))
                                    .foregroundStyle(TARSUI.ColorToken.silver)
                            }
                            .padding(12)
                            .background(TARSUI.ColorToken.surface3)
                            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                        }
                        .buttonStyle(.plain)
                        pickerRow(title: "Urgency") {
                            Picker("Urgency", selection: $urgency) {
                                ForEach(DeadlineUrgency.allCases, id: \.self) { item in
                                    Text(item.rawValue).tag(item)
                                }
                            }
                            .pickerStyle(.menu)
                            .tint(TARSUI.ColorToken.silver)
                        }
                        Text("Future: deadline event type maps to Calendar event type.")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundStyle(TARSUI.ColorToken.dimGray)
                        Button("Create Deadline") { createDeadline() }
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(TARSUI.ColorToken.black)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 10)
                            .background(TARSUI.ColorToken.silver)
                            .clipShape(Capsule())
                            .buttonStyle(.plain)
                    }
                }
            }
            .padding(TARSUI.padding)
        }
        .background(TARSUI.ColorToken.black.ignoresSafeArea())
        .sheet(isPresented: $showingStartPicker) {
            DeadlineDatePickerSheet(title: "Start", draft: $startDraft, includeTime: exactTime)
                .presentationDetents([.height(exactTime ? 440 : 385), .large])
                .presentationDragIndicator(.visible)
        }
        .sheet(isPresented: $showingEndPicker) {
            DeadlineDatePickerSheet(title: "End", draft: $endDraft, includeTime: exactTime)
                .presentationDetents([.height(exactTime ? 440 : 385), .large])
                .presentationDragIndicator(.visible)
        }
        .sheet(isPresented: $showingEventTypePicker) {
            EventTypePickerSheet(selection: $eventType)
                .presentationDetents([.medium])
                .presentationDragIndicator(.visible)
        }
    }

    private var notesField: some View {
        TextEditor(text: $notes)
            .frame(minHeight: 112)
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
    }

    private func field(_ placeholder: String, text: Binding<String>) -> some View {
        TextField(placeholder, text: text)
            .textFieldStyle(.plain)
            .font(.system(size: 14, weight: .medium))
            .foregroundStyle(TARSUI.ColorToken.white)
            .padding(12)
            .background(TARSUI.ColorToken.surface3)
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    private func pickerRow<Content: View>(title: String, @ViewBuilder content: () -> Content) -> some View {
        HStack {
            Text(title)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(TARSUI.ColorToken.dimGray)
            Spacer()
            content()
        }
        .padding(12)
        .background(TARSUI.ColorToken.surface3)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    private func createDeadline() {
        guard !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        let item = DeadlineItem(
            id: UUID(),
            title: title,
            subtitle: "",
            startDate: startDraft.displayText(includeTime: false),
            endDate: endDraft.displayText(includeTime: false),
            optionalTime: exactTime ? "\(startDraft.timeText)-\(endDraft.timeText)" : nil,
            startTime: exactTime ? startDraft.timeText : nil,
            endTime: exactTime ? endDraft.timeText : nil,
            remainingText: "28d 0h 0m left",
            progress: 0.05,
            urgency: urgency,
            eventType: eventType,
            colorName: eventType.rawValue,
            linkedCalendarEvent: "Calendar range event mock",
            notes: notes.isEmpty ? "Runtime deadline mock. Calendar sync is planned." : notes
        )
        deadlines.insert(item, at: 0)
        dismiss()
    }
}

struct DeadlineDateRow: View {
    let title: String
    let value: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack {
                Text(title)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(TARSUI.ColorToken.dimGray)
                Spacer()
                Text(value)
                    .font(.system(size: 14, weight: .semibold, design: .rounded))
                    .foregroundStyle(TARSUI.ColorToken.silver)
                    .monospacedDigit()
                Image(systemName: "calendar")
                    .foregroundStyle(TARSUI.ColorToken.dimGray)
            }
            .padding(12)
            .background(TARSUI.ColorToken.surface3)
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
        .buttonStyle(.plain)
    }
}

struct DeadlineDatePickerSheet: View {
    @Environment(\.dismiss) private var dismiss
    let title: String
    @Binding var draft: DeadlineDateDraft
    let includeTime: Bool
    @State private var selectedMonthIndex: Int
    @State private var selectedDayIndex: Int
    @State private var selectedHourIndex: Int
    @State private var selectedMinuteIndex: Int
    @State private var selectedYear: Int

    private let repeatCount = 5
    private let middleRepeat = 2
    private let years = Array(1900...2200)
    private var pickerCardHeight: CGFloat { includeTime ? 320 : 276 }
    private var wheelAreaHeight: CGFloat { 170 }
    private var topPadding: CGFloat { includeTime ? 24 : 26 }
    private var bottomPadding: CGFloat { includeTime ? 22 : 24 }

    init(title: String, draft: Binding<DeadlineDateDraft>, includeTime: Bool) {
        self.title = title
        self._draft = draft
        self.includeTime = includeTime
        let value = draft.wrappedValue
        let dayCount = MonthInfo.daysInMonth(month: value.month, year: value.year)
        _selectedMonthIndex = State(initialValue: 2 * 12 + max(0, value.month - 1))
        _selectedDayIndex = State(initialValue: 2 * dayCount + max(0, min(value.day, dayCount) - 1))
        _selectedHourIndex = State(initialValue: 2 * 24 + value.hour)
        _selectedMinuteIndex = State(initialValue: 2 * 60 + value.minute)
        _selectedYear = State(initialValue: value.year)
    }

    var body: some View {
        VStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 14) {
                SheetHeader(title: title, subtitle: "Date picker")
                Text(draft.displayText(includeTime: includeTime))
                    .font(.system(size: 15, weight: .semibold, design: .rounded))
                    .foregroundStyle(TARSUI.ColorToken.silver)
                    .monospacedDigit()
                adaptivePicker
                Button("Done") { dismiss() }
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(TARSUI.ColorToken.black)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(TARSUI.ColorToken.silver)
                    .clipShape(Capsule())
                    .buttonStyle(.plain)
            }
            .padding(.top, topPadding)
            .padding(.bottom, bottomPadding)
            .padding(.horizontal, 16)
            .frame(minHeight: pickerCardHeight, alignment: .top)
            .background(TARSUI.ColorToken.surface2)
            .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 28, style: .continuous).stroke(TARSUI.ColorToken.dimGray.opacity(0.35), lineWidth: 1))
        }
        .padding(.horizontal, 14)
        .padding(.vertical, includeTime ? 16 : 20)
        .background(Color.clear)
        .onAppear { syncDraftFromIndices() }
        .onChange(of: selectedMonthIndex) { _, _ in updateMonthFromIndex() }
        .onChange(of: selectedDayIndex) { _, _ in updateDayFromIndex() }
        .onChange(of: selectedYear) { _, _ in updateYearFromSelection() }
        .onChange(of: selectedHourIndex) { _, _ in draft.hour = cyclicValue(selectedHourIndex, count: 24) }
        .onChange(of: selectedMinuteIndex) { _, _ in draft.minute = cyclicValue(selectedMinuteIndex, count: 60) }
    }

    private var adaptivePicker: some View {
        GeometryReader { proxy in
            let compact = proxy.size.width < 430
            let spacing: CGFloat = compact ? 3 : 8
            let fontSize: CGFloat = compact ? 15 : 18
            let monthWidth: CGFloat = includeTime ? (compact ? 64 : 86) : (compact ? 82 : 104)
            let dayWidth: CGFloat = includeTime ? (compact ? 46 : 58) : (compact ? 62 : 74)
            let yearWidth: CGFloat = includeTime ? (compact ? 62 : 74) : (compact ? 84 : 96)
            let timeWidth: CGFloat = compact ? 44 : 58

            VStack(spacing: 8) {
                labelsRow(spacing: spacing, monthWidth: monthWidth, dayWidth: dayWidth, yearWidth: yearWidth, timeWidth: timeWidth)
                wheelArea(spacing: spacing, fontSize: fontSize, monthWidth: monthWidth, dayWidth: dayWidth, yearWidth: yearWidth, timeWidth: timeWidth)
            }
            .frame(maxWidth: .infinity)
        }
        .frame(height: includeTime ? 226 : 206)
    }

    private func labelsRow(spacing: CGFloat, monthWidth: CGFloat, dayWidth: CGFloat, yearWidth: CGFloat, timeWidth: CGFloat) -> some View {
        HStack(spacing: spacing) {
            wheelLabel("Month", width: monthWidth)
            wheelLabel("Day", width: dayWidth)
            wheelLabel("Year", width: yearWidth)
            if includeTime {
                wheelLabel("Hour", width: timeWidth)
                wheelLabel("Min", width: timeWidth)
            }
        }
        .frame(maxWidth: .infinity, alignment: .center)
    }

    private func wheelArea(spacing: CGFloat, fontSize: CGFloat, monthWidth: CGFloat, dayWidth: CGFloat, yearWidth: CGFloat, timeWidth: CGFloat) -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(TARSUI.ColorToken.silver.opacity(0.10))
                .frame(maxWidth: .infinity)
                .frame(height: 36)
            HStack(spacing: spacing) {
                monthPicker(width: monthWidth, fontSize: fontSize)
                dayPicker(width: dayWidth, fontSize: fontSize)
                yearPicker(width: yearWidth, fontSize: fontSize)
                if includeTime {
                    hourPicker(width: timeWidth, fontSize: fontSize)
                    minutePicker(width: timeWidth, fontSize: fontSize)
                }
            }
            .frame(height: wheelAreaHeight)
        }
        .frame(height: wheelAreaHeight)
        .padding(.horizontal, 8)
        .background(TARSUI.ColorToken.surface3.opacity(0.68))
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(TARSUI.ColorToken.dimGray.opacity(0.18), lineWidth: 1))
    }

    private func monthPicker(width: CGFloat, fontSize: CGFloat) -> some View {
        Picker("Month", selection: $selectedMonthIndex) {
            ForEach(monthIndices, id: \.self) { index in
                Text(MonthInfo.shortName(for: monthValue(for: index)))
                    .font(.system(size: fontSize, weight: .regular, design: .rounded))
                    .minimumScaleFactor(0.8)
                    .tag(index)
            }
        }
        .pickerStyle(.wheel)
        .labelsHidden()
        .frame(width: width)
    }

    private func dayPicker(width: CGFloat, fontSize: CGFloat) -> some View {
        Picker("Day", selection: $selectedDayIndex) {
            ForEach(dayIndices, id: \.self) { index in
                Text("\(dayValue(for: index))")
                    .font(.system(size: fontSize, weight: .regular, design: .rounded))
                    .minimumScaleFactor(0.8)
                    .tag(index)
            }
        }
        .pickerStyle(.wheel)
        .labelsHidden()
        .frame(width: width)
    }

    private func yearPicker(width: CGFloat, fontSize: CGFloat) -> some View {
        Picker("Year", selection: $selectedYear) {
            ForEach(years, id: \.self) { year in
                Text(String(year))
                    .font(.system(size: fontSize, weight: .regular, design: .rounded))
                    .monospacedDigit()
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                    .fixedSize(horizontal: true, vertical: false)
                    .tag(year)
            }
        }
        .pickerStyle(.wheel)
        .labelsHidden()
        .frame(width: width)
    }

    private func hourPicker(width: CGFloat, fontSize: CGFloat) -> some View {
        Picker("Hour", selection: $selectedHourIndex) {
            ForEach(hourIndices, id: \.self) { index in
                Text(String(format: "%02d", cyclicValue(index, count: 24)))
                    .font(.system(size: fontSize, weight: .regular, design: .rounded))
                    .minimumScaleFactor(0.8)
                    .tag(index)
            }
        }
        .pickerStyle(.wheel)
        .labelsHidden()
        .frame(width: width)
    }

    private func minutePicker(width: CGFloat, fontSize: CGFloat) -> some View {
        Picker("Minute", selection: $selectedMinuteIndex) {
            ForEach(minuteIndices, id: \.self) { index in
                Text(String(format: "%02d", cyclicValue(index, count: 60)))
                    .font(.system(size: fontSize, weight: .regular, design: .rounded))
                    .minimumScaleFactor(0.8)
                    .tag(index)
            }
        }
        .pickerStyle(.wheel)
        .labelsHidden()
        .frame(width: width)
    }

    private var monthIndices: [Int] { Array(0..<(12 * repeatCount)) }
    private var dayIndices: [Int] { Array(0..<(currentDayCount * repeatCount)) }
    private var hourIndices: [Int] { Array(0..<(24 * repeatCount)) }
    private var minuteIndices: [Int] { Array(0..<(60 * repeatCount)) }
    private var currentDayCount: Int { MonthInfo.daysInMonth(month: draft.month, year: selectedYear) }

    private func wheelLabel(_ title: String, width: CGFloat) -> some View {
        Text(title)
            .font(.system(size: 10, weight: .semibold))
            .foregroundStyle(TARSUI.ColorToken.dimGray)
            .frame(width: width)
    }

    private func syncDraftFromIndices() {
        draft.year = selectedYear
        draft.month = monthValue(for: selectedMonthIndex)
        draft.day = min(dayValue(for: selectedDayIndex), MonthInfo.daysInMonth(month: draft.month, year: selectedYear))
        draft.hour = cyclicValue(selectedHourIndex, count: 24)
        draft.minute = cyclicValue(selectedMinuteIndex, count: 60)
        recenterDayIndex()
    }

    private func updateMonthFromIndex() {
        draft.month = monthValue(for: selectedMonthIndex)
        clampDay()
    }

    private func updateDayFromIndex() {
        draft.day = dayValue(for: selectedDayIndex)
    }

    private func updateYearFromSelection() {
        draft.year = selectedYear
        clampDay()
    }

    private func clampDay() {
        let maxDay = MonthInfo.daysInMonth(month: draft.month, year: selectedYear)
        draft.day = min(draft.day, maxDay)
        recenterDayIndex()
    }

    private func recenterDayIndex() {
        let maxDay = MonthInfo.daysInMonth(month: draft.month, year: selectedYear)
        selectedDayIndex = middleRepeat * maxDay + max(0, min(draft.day, maxDay) - 1)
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
}

struct EventTypePickerSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var selection: DeadlineEventType

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                SheetHeader(title: "Event Type", subtitle: "Future Calendar mapping")
                Text("Future: deadline event type maps to Calendar event type.")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(TARSUI.ColorToken.dimGray)
                ForEach(DeadlineEventType.allCases, id: \.self) { type in
                    Button {
                        selection = type
                        dismiss()
                    } label: {
                        HStack(spacing: 12) {
                            Circle().fill(type.tint).frame(width: 12, height: 12)
                            Text(type.rawValue)
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundStyle(TARSUI.ColorToken.silver)
                            Spacer()
                            if selection == type {
                                Image(systemName: "checkmark")
                                    .foregroundStyle(TARSUI.ColorToken.green)
                            }
                        }
                        .padding(14)
                        .background(TARSUI.ColorToken.surface2)
                        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(TARSUI.padding)
        }
        .background(TARSUI.ColorToken.black.ignoresSafeArea())
    }
}

struct CounterDot: View {
    let value: Int
    let tint: Color

    var body: some View {
        Text("\(value)")
            .font(.system(size: 13, weight: .bold, design: .rounded))
            .foregroundStyle(TARSUI.ColorToken.black)
            .monospacedDigit()
            .frame(minWidth: 30, minHeight: 26)
            .padding(.horizontal, 4)
            .background(tint)
            .clipShape(RoundedRectangle(cornerRadius: 13, style: .continuous))
    }
}

struct UrgencyPill: View {
    let urgency: DeadlineUrgency

    var body: some View {
        Text(urgency.rawValue)
            .font(.system(size: 11, weight: .semibold))
            .foregroundStyle(urgency.color)
            .padding(.horizontal, 9)
            .padding(.vertical, 6)
            .background(urgency.color.opacity(0.14))
            .clipShape(Capsule())
    }
}

struct ProgressLine: View {
    let progress: Double
    let tint: Color

    var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .leading) {
                Capsule().fill(TARSUI.ColorToken.surface4)
                Capsule()
                    .fill(tint)
                    .frame(width: proxy.size.width * min(max(progress, 0), 1))
            }
        }
        .frame(height: TARSUI.progressBarHeight)
        .accessibilityLabel("Progress \(Int(progress * 100)) percent")
    }
}

struct TARSCard<Content: View>: View {
    @ViewBuilder var content: Content

    var body: some View {
        content
            .padding(16)
            .background(TARSUI.ColorToken.surface2)
            .clipShape(RoundedRectangle(cornerRadius: TARSUI.cardRadius, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: TARSUI.cardRadius, style: .continuous).stroke(TARSUI.ColorToken.dimGray.opacity(0.25), lineWidth: 1))
    }
}

struct SheetHeader: View {
    let title: String
    let subtitle: String

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.system(size: 26, weight: .semibold, design: .rounded))
                .foregroundStyle(TARSUI.ColorToken.white)
                .lineLimit(2)
            Text(subtitle)
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(TARSUI.ColorToken.dimGray)
                .lineLimit(2)
        }
    }
}

struct DetailRow: View {
    let title: String
    let value: String

    var body: some View {
        HStack(alignment: .top) {
            Text(title)
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(TARSUI.ColorToken.dimGray)
                .frame(width: 116, alignment: .leading)
            Text(value)
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(TARSUI.ColorToken.silver)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

struct EmptySectionRow: View {
    var body: some View {
        Text("No deadlines here")
            .font(.system(size: 12, weight: .medium))
            .foregroundStyle(TARSUI.ColorToken.dimGray)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(14)
            .background(TARSUI.ColorToken.surface1)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }
}

// Future integration:
// DeadlineItem will create or update Calendar range events.
// startDate/endDate map to CalendarEvent.startDay/endDay.
// eventType/colorName map to Calendar event type/color.
// Tasks and Roadmap may attach linked work items to this deadline.
extension DeadlineItem {
    static let mockData: [DeadlineItem] = [
        DeadlineItem(id: UUID(), title: "ЕГЭ информатика", subtitle: "Exam preparation checkpoint", startDate: "Jun 03", endDate: "Jun 19", optionalTime: "10:00", startTime: "09:30", endTime: "18:45", remainingText: "0d 0h 45m left", progress: 0.99, urgency: .critical, eventType: .exam, colorName: "red", linkedCalendarEvent: "Calendar range: Jun 03-Jun 19", notes: "Keep practice blocks attached to calendar and tasks."),
        DeadlineItem(id: UUID(), title: "IELTS writing block", subtitle: "Essay drafts and review", startDate: "Jun 05", endDate: "Jun 12", optionalTime: "18:30", startTime: "10:00", endTime: "18:30", remainingText: "12d 4h 20m left", progress: 0.45, urgency: .high, eventType: .study, colorName: "blue-gray", linkedCalendarEvent: "Calendar range: Jun 05-Jun 12", notes: "Writing task 2, examples, review checklist."),
        DeadlineItem(id: UUID(), title: "TARS calendar prototype", subtitle: "Month grid and timeline polish", startDate: "Jun 08", endDate: "Jun 18", optionalTime: nil, startTime: nil, endTime: nil, remainingText: "12d 0h 0m left", progress: 0.50, urgency: .high, eventType: .project, colorName: "amber", linkedCalendarEvent: "Calendar range: Jun 08-Jun 18", notes: "Calendar sync will become a range event."),
        DeadlineItem(id: UUID(), title: "Database module draft", subtitle: "Schema and local cache direction", startDate: "Jun 11", endDate: "Jun 24", optionalTime: "14:00", startTime: "14:00", endTime: "16:15", remainingText: "28d 0h 0m left", progress: 0.01, urgency: .medium, eventType: .system, colorName: "gray", linkedCalendarEvent: "Calendar range: Jun 11-Jun 24", notes: "No real database here. This is a placeholder dependency."),
        DeadlineItem(id: UUID(), title: "Roadmap architecture", subtitle: "Cases, plans, milestones", startDate: "Jun 13", endDate: "Jun 28", optionalTime: nil, startTime: nil, endTime: nil, remainingText: "28d 0h 0m left", progress: 0.0, urgency: .medium, eventType: .roadmap, colorName: "purple", linkedCalendarEvent: "Calendar range: Jun 13-Jun 28", notes: "Roadmap module will attach execution plan links later."),
        DeadlineItem(id: UUID(), title: "SeaNet protection", subtitle: "Protection notes and review", startDate: "Jun 15", endDate: "Jun 22", optionalTime: "09:00", startTime: "09:00", endTime: "21:00", remainingText: "3d 2h 10m left", progress: 0.64, urgency: .critical, eventType: .project, colorName: "amber", linkedCalendarEvent: "Calendar range: Jun 15-Jun 22", notes: "Critical project marker for future tracking."),
        DeadlineItem(id: UUID(), title: "Documents cleanup", subtitle: "Files and archived notes", startDate: "Jun 20", endDate: "Jun 30", optionalTime: nil, startTime: nil, endTime: nil, remainingText: "20d 8h 0m left", progress: 0.18, urgency: .low, eventType: .document, colorName: "silver", linkedCalendarEvent: "Calendar range: Jun 20-Jun 30", notes: "Cleanup can be pushed later if needed."),
        DeadlineItem(id: UUID(), title: "Weekly review", subtitle: "Close finished loops", startDate: "Jun 10", endDate: "Jun 14", optionalTime: "20:00", startTime: "20:00", endTime: "21:00", remainingText: "Closed", progress: 1.0, urgency: .low, eventType: .personal, colorName: "green", linkedCalendarEvent: "Calendar range: Jun 10-Jun 14", notes: "Completed mock item.")
    ]
}

extension Color {
    init(hex: String) {
        let value = UInt64(hex.hasPrefix("#") ? String(hex.dropFirst()) : hex, radix: 16) ?? 0
        self.init(.sRGB, red: Double((value >> 16) & 255) / 255, green: Double((value >> 8) & 255) / 255, blue: Double(value & 255) / 255, opacity: 1)
    }
}
