import SwiftUI

// Future integration:
// Fair To-Do tasks are local to Tasks module.
// Calendar-linked tasks will be received from Calendar module.
// Linked files and notes will be resolved through Database module.
// Server sync will happen later through HTTPS API.
//
// Future AI routing:
// Qwen/server-side assistant will analyze due time, deadline pressure,
// calendar context and task metadata.
// Tasks can be reclassified between Scheduled, Today, Fair To-Do,
// Waiting/Later and Done depending on urgency and execution state.
// Example: a scheduled task with a deadline in 3 hours may be promoted
// into Fair To-Do / priority execution queue.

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
        static let red = Color(hex: "#D56A6A")
    }

    static let spacing: CGFloat = 16
    static let smallSpacing: CGFloat = 8
    static let padding: CGFloat = 18
    static let radius: CGFloat = 22
    static let rowHeight: CGFloat = 48
    static let sectionSpacing: CGFloat = 18
    static let checkboxSize: CGFloat = 24
}

@main
struct TasksPrototypeApp: App {
    var body: some Scene {
        WindowGroup { TasksRootView() }
    }
}

struct TasksRootView: View {
    var body: some View {
        NavigationStack { TasksView() }
            .preferredColorScheme(.dark)
    }
}

enum TaskKind: String, CaseIterable, Hashable {
    case fairTodo = "Fair To-Do"
    case calendarLinked = "Calendar-linked"
}

enum TaskStatus: String, CaseIterable, Hashable {
    case open = "Open"
    case inProgress = "In Progress"
    case waiting = "Waiting"
    case done = "Done"
}

enum TaskPriority: String, CaseIterable, Hashable {
    case low = "Low"
    case medium = "Medium"
    case high = "High"
    case critical = "Critical"
}

struct TARSTaskItem: Identifiable, Hashable {
    let id: UUID
    var title: String
    var kind: TaskKind
    var status: TaskStatus
    var priority: TaskPriority
    var dueDate: String?
    var dueTime: String?
    var linkedEventTitle: String?
    var linkedFileTitle: String?
    var notes: String
    var isDone: Bool
}

struct TasksView: View {
    @State private var tasks: [TARSTaskItem] = TARSTaskItem.mockData
    @State private var selectedTask: TARSTaskItem?
    @State private var editingTask: TARSTaskItem?
    @State private var showingAddTask = false
    @State private var showingArchive = false

    var body: some View {
        GeometryReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: TARSUI.sectionSpacing) {
                    topBar
                    taskSections
                    TasksSummaryFooter(metrics: summaryMetrics)
                }
                .padding(proxy.size.width < 620 ? 14 : 20)
                .frame(maxWidth: 980)
                .frame(maxWidth: .infinity)
            }
            .background(TARSUI.ColorToken.black.ignoresSafeArea())
        }
        .sheet(item: $selectedTask) { task in
            TaskDetailPopup(task: task)
                .presentationDetents([.medium])
        }
        .sheet(item: $editingTask) { task in
            EditTaskSheet(task: task, tasks: $tasks)
                .presentationDetents([.medium, .large])
        }
        .sheet(isPresented: $showingAddTask) {
            AddTaskSheet(tasks: $tasks)
                .presentationDetents([.medium, .large])
        }
        .sheet(isPresented: $showingArchive) {
            TaskArchiveSheet(tasks: $tasks)
                .presentationDetents([.medium, .large])
        }
    }

    private var topBar: some View {
        HStack(spacing: TARSUI.spacing) {
            Text("Tasks")
                .font(.system(size: 30, weight: .semibold, design: .rounded))
                .foregroundStyle(TARSUI.ColorToken.white)
            Spacer()
            Button { showingArchive = true } label: {
                Image(systemName: "archivebox")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(TARSUI.ColorToken.black)
                    .frame(width: 38, height: 38)
                    .background(TARSUI.ColorToken.silver)
                    .clipShape(Circle())
            }
            .buttonStyle(.plain)
            Button { showingAddTask = true } label: {
                Image(systemName: "plus")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(TARSUI.ColorToken.black)
                    .frame(width: 38, height: 38)
                    .background(TARSUI.ColorToken.silver)
                    .clipShape(Circle())
            }
            .buttonStyle(.plain)
        }
    }

    private var taskSections: some View {
        VStack(spacing: TARSUI.sectionSpacing) {
            TaskTableSection(title: "Fair To-Do", tasks: fairTodoTasks, onToggle: toggleTask, onOpen: openTask, onEdit: editTask)
            TaskTableSection(title: "Today", tasks: todayTasks, onToggle: toggleTask, onOpen: openTask, onEdit: editTask)
            TaskTableSection(title: "Scheduled", tasks: scheduledTasks, onToggle: toggleTask, onOpen: openTask, onEdit: editTask)
            TaskTableSection(title: "Waiting / Later", tasks: waitingTasks, onToggle: toggleTask, onOpen: openTask, onEdit: editTask)
        }
    }

    private var fairTodoTasks: [TARSTaskItem] { tasks.filter { $0.kind == .fairTodo && !$0.isDone && $0.status != .waiting } }
    private var todayTasks: [TARSTaskItem] { tasks.filter { $0.kind == .calendarLinked && !$0.isDone && $0.dueDate == "Today" } }
    private var scheduledTasks: [TARSTaskItem] { tasks.filter { $0.kind == .calendarLinked && !$0.isDone && $0.dueDate != "Today" && $0.status != .waiting } }
    private var waitingTasks: [TARSTaskItem] { tasks.filter { !$0.isDone && $0.status == .waiting } }
    private var doneTasks: [TARSTaskItem] { tasks.filter { $0.isDone } }

    private var summaryMetrics: [SummaryMetric] {
        [
            SummaryMetric(title: "Fair To-Do", value: "\(fairTodoTasks.count)"),
            SummaryMetric(title: "Today", value: "\(todayTasks.count)"),
            SummaryMetric(title: "Scheduled", value: "\(scheduledTasks.count)"),
            SummaryMetric(title: "Done", value: "\(doneTasks.count)")
        ]
    }

    private func toggleTask(_ task: TARSTaskItem) {
        guard let index = tasks.firstIndex(where: { $0.id == task.id }) else { return }
        tasks[index].isDone = true
        tasks[index].status = .done
    }

    private func openTask(_ task: TARSTaskItem) {
        selectedTask = task
    }

    private func editTask(_ task: TARSTaskItem) {
        selectedTask = nil
        editingTask = task
    }
}

struct SummaryMetric: Identifiable {
    let id = UUID()
    let title: String
    let value: String
}

struct TasksSummaryFooter: View {
    let metrics: [SummaryMetric]

    var body: some View {
        HStack(spacing: 6) {
            Text("Tasks summary")
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(TARSUI.ColorToken.dimGray)
            Text(metrics.map { metric in "\(shortTitle(metric.title)) \(metric.value)" }.joined(separator: " · "))
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(TARSUI.ColorToken.silver)
                .lineLimit(1)
                .minimumScaleFactor(0.75)
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(TARSUI.ColorToken.surface1)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(TARSUI.ColorToken.dimGray.opacity(0.22), lineWidth: 1))
    }

    private func shortTitle(_ title: String) -> String {
        title == "Fair To-Do" ? "Fair" : title
    }
}

struct TaskTableSection: View {
    let title: String
    let tasks: [TARSTaskItem]
    let onToggle: (TARSTaskItem) -> Void
    let onOpen: (TARSTaskItem) -> Void
    let onEdit: (TARSTaskItem) -> Void

    var body: some View {
        TARSCard {
            VStack(alignment: .leading, spacing: 0) {
                Text(title)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(TARSUI.ColorToken.white)
                    .padding(.bottom, 10)
                if tasks.isEmpty {
                    Text("No tasks")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(TARSUI.ColorToken.dimGray)
                        .frame(height: TARSUI.rowHeight, alignment: .leading)
                } else {
                    ForEach(tasks) { task in
                        TaskRow(task: task, onToggle: onToggle, onOpen: onOpen, onEdit: onEdit)
                        if task.id != tasks.last?.id {
                            Divider().overlay(TARSUI.ColorToken.dimGray.opacity(0.45))
                        }
                    }
                }
            }
        }
    }
}

struct TaskRow: View {
    let task: TARSTaskItem
    let onToggle: (TARSTaskItem) -> Void
    let onOpen: (TARSTaskItem) -> Void
    let onEdit: (TARSTaskItem) -> Void

    var body: some View {
        HStack(spacing: 12) {
            Button { onToggle(task) } label: {
                Image(systemName: task.isDone ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: TARSUI.checkboxSize, weight: .semibold))
                    .foregroundStyle(task.isDone ? TARSUI.ColorToken.silver : TARSUI.ColorToken.dimGray)
                    .frame(width: TARSUI.checkboxSize, height: TARSUI.checkboxSize)
            }
            .buttonStyle(.plain)

            VStack(alignment: .leading, spacing: 2) {
                Text(task.title)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(TARSUI.ColorToken.white)
                    .strikethrough(task.isDone, color: TARSUI.ColorToken.silver)
                    .lineLimit(1)
                if let detail = rowDetail(for: task) {
                    Text(detail)
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(TARSUI.ColorToken.dimGray)
                        .lineLimit(1)
                }
            }
            .opacity(task.isDone ? 0.55 : 1)
            .contentShape(Rectangle())
            .onTapGesture(count: 2) { onEdit(task) }
            .onTapGesture { onOpen(task) }

            Spacer(minLength: 8)
            StatusPill(text: task.isDone ? TaskStatus.done.rawValue : task.status.rawValue, priority: task.priority)
        }
        .frame(minHeight: TARSUI.rowHeight)
    }

    private func rowDetail(for task: TARSTaskItem) -> String? {
        if let dueTime = task.dueTime { return dueTime }
        if let linkedEventTitle = task.linkedEventTitle { return linkedEventTitle }
        return task.kind == .calendarLinked ? "Calendar mock" : nil
    }
}

struct StatusPill: View {
    let text: String
    let priority: TaskPriority

    var body: some View {
        Text(text)
            .font(.system(size: 11, weight: .semibold))
            .foregroundStyle(TARSUI.ColorToken.silver)
            .lineLimit(1)
            .padding(.horizontal, 9)
            .padding(.vertical, 5)
            .background(background)
            .clipShape(Capsule())
    }

    private var background: Color {
        switch priority {
        case .critical: return TARSUI.ColorToken.surface5
        case .high: return TARSUI.ColorToken.surface4
        case .medium: return TARSUI.ColorToken.surface3
        case .low: return TARSUI.ColorToken.surface2
        }
    }
}


struct EditTaskSheet: View {
    @Environment(\.dismiss) private var dismiss
    let task: TARSTaskItem
    @Binding var tasks: [TARSTaskItem]
    @State private var title: String
    @State private var kind: TaskKind
    @State private var status: TaskStatus
    @State private var priority: TaskPriority
    @State private var dueDate: String
    @State private var dueTime: String
    @State private var notes: String

    init(task: TARSTaskItem, tasks: Binding<[TARSTaskItem]>) {
        self.task = task
        self._tasks = tasks
        self._title = State(initialValue: task.title)
        self._kind = State(initialValue: task.kind)
        self._status = State(initialValue: task.status)
        self._priority = State(initialValue: task.priority)
        self._dueDate = State(initialValue: task.dueDate ?? "")
        self._dueTime = State(initialValue: task.dueTime ?? "")
        self._notes = State(initialValue: task.notes)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                TARSSectionHeader(title: "Edit Task", subtitle: "Runtime mock edit")
                TARSCard {
                    VStack(alignment: .leading, spacing: 12) {
                        editField("Title", text: $title)
                        pickerRow("Kind") {
                            Picker("Kind", selection: $kind) {
                                ForEach(TaskKind.allCases, id: \.self) { item in
                                    Text(item.rawValue).tag(item)
                                }
                            }
                            .pickerStyle(.menu)
                            .tint(TARSUI.ColorToken.silver)
                        }
                        pickerRow("Status") {
                            Picker("Status", selection: $status) {
                                ForEach(TaskStatus.allCases, id: \.self) { item in
                                    Text(item.rawValue).tag(item)
                                }
                            }
                            .pickerStyle(.menu)
                            .tint(TARSUI.ColorToken.silver)
                        }
                        pickerRow("Priority") {
                            Picker("Priority", selection: $priority) {
                                ForEach(TaskPriority.allCases, id: \.self) { item in
                                    Text(item.rawValue).tag(item)
                                }
                            }
                            .pickerStyle(.menu)
                            .tint(TARSUI.ColorToken.silver)
                        }
                        editField("Date", text: $dueDate)
                        editField("Time", text: $dueTime)
                        notesEditor
                        HStack(spacing: 10) {
                            Button("Save Changes") { saveChanges() }
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundStyle(TARSUI.ColorToken.black)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 10)
                                .background(TARSUI.ColorToken.silver)
                                .clipShape(Capsule())
                                .buttonStyle(.plain)
                            Button("Delete Task") { deleteTask() }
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
            .padding(18)
        }
        .background(TARSUI.ColorToken.black.ignoresSafeArea())
    }

    private var notesEditor: some View {
        TextEditor(text: $notes)
            .frame(minHeight: 96)
            .scrollContentBackground(.hidden)
            .foregroundStyle(TARSUI.ColorToken.white)
            .padding(10)
            .background(TARSUI.ColorToken.surface3)
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(alignment: .topLeading) {
                if notes.isEmpty {
                    Text("Extra info / Notes")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(TARSUI.ColorToken.dimGray)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 18)
                }
            }
    }

    private func editField(_ placeholder: String, text: Binding<String>) -> some View {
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
        guard let index = tasks.firstIndex(where: { $0.id == task.id }) else { return }
        tasks[index].title = title.isEmpty ? task.title : title
        tasks[index].kind = kind
        tasks[index].status = status
        tasks[index].priority = priority
        tasks[index].dueDate = dueDate.isEmpty ? nil : dueDate
        tasks[index].dueTime = dueTime.isEmpty ? nil : dueTime
        tasks[index].notes = notes
        tasks[index].isDone = status == .done
        dismiss()
    }

    private func deleteTask() {
        tasks.removeAll { $0.id == task.id }
        dismiss()
    }
}

struct TaskArchiveSheet: View {
    @Binding var tasks: [TARSTaskItem]

    private var completedTasks: [TARSTaskItem] {
        tasks.filter { $0.isDone }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                TARSSectionHeader(title: "Task Archive", subtitle: "Completed tasks")
                if completedTasks.isEmpty {
                    TARSCard {
                        Text("Empty archive")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundStyle(TARSUI.ColorToken.dimGray)
                    }
                } else {
                    ForEach(completedTasks) { task in
                        TARSCard {
                            VStack(alignment: .leading, spacing: 10) {
                                Text(task.title)
                                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                                    .foregroundStyle(TARSUI.ColorToken.white)
                                    .lineLimit(1)
                                HStack(spacing: 8) {
                                    StatusPill(text: task.priority.rawValue, priority: task.priority)
                                    Text(task.kind.rawValue)
                                        .font(.system(size: 12, weight: .semibold))
                                        .foregroundStyle(TARSUI.ColorToken.silver)
                                    Spacer()
                                    Text("Completed mock")
                                        .font(.system(size: 11, weight: .semibold))
                                        .foregroundStyle(TARSUI.ColorToken.dimGray)
                                }
                                Text(task.notes.isEmpty ? "No notes" : task.notes)
                                    .font(.system(size: 12, weight: .medium))
                                    .foregroundStyle(TARSUI.ColorToken.dimGray)
                                    .lineLimit(2)
                                Button { restoreTask(task) } label: {
                                    Label("Return to active", systemImage: "arrow.uturn.backward")
                                        .font(.system(size: 13, weight: .semibold))
                                        .foregroundStyle(TARSUI.ColorToken.black)
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 8)
                                        .background(TARSUI.ColorToken.silver)
                                        .clipShape(Capsule())
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }
            }
            .padding(18)
        }
        .background(TARSUI.ColorToken.black.ignoresSafeArea())
    }

    private func restoreTask(_ task: TARSTaskItem) {
        guard let index = tasks.firstIndex(where: { $0.id == task.id }) else { return }
        tasks[index].isDone = false
        tasks[index].status = .open
    }
}

struct TaskDetailPopup: View {
    let task: TARSTaskItem

    private var dateTimeText: String {
        let date = task.dueDate ?? "none"
        let time = task.dueTime ?? ""
        return time.isEmpty ? date : "\(date), \(time)"
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                TARSSectionHeader(title: task.title, subtitle: task.kind.rawValue)
                DetailGrid(rows: [
                    ("Title", task.title),
                    ("Kind", task.kind.rawValue),
                    ("Status", task.isDone ? TaskStatus.done.rawValue : task.status.rawValue),
                    ("Priority", task.priority.rawValue),
                    ("Date / Time", dateTimeText),
                    ("Linked event", task.linkedEventTitle ?? "none"),
                    ("Extra info", task.notes.isEmpty ? "placeholder" : task.notes),
                    ("Database links", task.linkedFileTitle ?? "Future placeholder")
                ])
                TARSCard {
                    Text("Future: linked files and notes will be resolved through Database module.")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(TARSUI.ColorToken.silver)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .padding(18)
        }
        .background(TARSUI.ColorToken.black.ignoresSafeArea())
    }
}

struct DetailGrid: View {
    let rows: [(String, String)]

    var body: some View {
        TARSCard {
            VStack(spacing: 10) {
                ForEach(rows.indices, id: \.self) { index in
                    HStack(alignment: .top) {
                        Text(rows[index].0)
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(TARSUI.ColorToken.dimGray)
                            .frame(width: 110, alignment: .leading)
                        Text(rows[index].1)
                            .font(.system(size: 13, weight: .medium))
                            .foregroundStyle(TARSUI.ColorToken.silver)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
            }
        }
    }
}

struct AddTaskSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var tasks: [TARSTaskItem]
    @State private var quickTitle = ""
    @State private var scheduledTitle = ""
    @State private var scheduledDateTime = ""
    @State private var scheduledExtraInfo = ""
    @State private var selectedPriority: TaskPriority = .medium

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                TARSSectionHeader(title: "Add Task", subtitle: "Runtime prototype")
                TARSCard {
                    VStack(alignment: .leading, spacing: 12) {
                        TARSSectionHeader(title: "Quick Fair To-Do", subtitle: "Created directly inside Tasks")
                        TextField("Task title", text: $quickTitle)
                            .textFieldStyle(.plain)
                            .padding(12)
                            .foregroundStyle(TARSUI.ColorToken.white)
                            .background(TARSUI.ColorToken.surface3)
                            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                        Button("Add Fair To-Do") { addFairTodo() }
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(TARSUI.ColorToken.black)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 9)
                            .background(TARSUI.ColorToken.silver)
                            .clipShape(Capsule())
                            .buttonStyle(.plain)
                    }
                }
                TARSCard {
                    VStack(alignment: .leading, spacing: 12) {
                        TARSSectionHeader(title: "Full Scheduled Task", subtitle: "Calendar-linked mock")
                        TextField("Title", text: $scheduledTitle)
                            .textFieldStyle(.plain)
                            .padding(12)
                            .foregroundStyle(TARSUI.ColorToken.white)
                            .background(TARSUI.ColorToken.surface3)
                            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                        TextField("Date & Time · Jun 12, 15:30", text: $scheduledDateTime)
                            .textFieldStyle(.plain)
                            .padding(12)
                            .foregroundStyle(TARSUI.ColorToken.white)
                            .background(TARSUI.ColorToken.surface3)
                            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                        TextEditor(text: $scheduledExtraInfo)
                            .frame(minHeight: 86)
                            .scrollContentBackground(.hidden)
                            .foregroundStyle(TARSUI.ColorToken.white)
                            .padding(10)
                            .background(TARSUI.ColorToken.surface3)
                            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                            .overlay(alignment: .topLeading) {
                                if scheduledExtraInfo.isEmpty {
                                    Text("Extra info: link, file, notes, уточнения")
                                        .font(.system(size: 13, weight: .medium))
                                        .foregroundStyle(TARSUI.ColorToken.dimGray)
                                        .padding(.horizontal, 16)
                                        .padding(.vertical, 18)
                                }
                            }
                        PriorityPicker(selection: $selectedPriority)
                        Text("Future: scheduled tasks are pushed to Calendar first, then returned to Tasks as calendar-linked items.")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundStyle(TARSUI.ColorToken.dimGray)
                            .fixedSize(horizontal: false, vertical: true)
                        Button("Create Scheduled Task") { addScheduledMock() }
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(TARSUI.ColorToken.silver)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 9)
                            .background(TARSUI.ColorToken.surface3)
                            .clipShape(Capsule())
                            .buttonStyle(.plain)
                    }
                }
            }
            .padding(18)
        }
        .background(TARSUI.ColorToken.black.ignoresSafeArea())
    }

    private func addFairTodo() {
        guard !quickTitle.isEmpty else { return }
        tasks.append(TARSTaskItem(
            id: UUID(),
            title: quickTitle,
            kind: .fairTodo,
            status: .open,
            priority: .medium,
            dueDate: nil,
            dueTime: nil,
            linkedEventTitle: nil,
            linkedFileTitle: nil,
            notes: "Created in runtime prototype.",
            isDone: false
        ))
        quickTitle = ""
        dismiss()
    }

    private func addScheduledMock() {
        guard !scheduledTitle.isEmpty else { return }
        tasks.append(TARSTaskItem(
            id: UUID(),
            title: scheduledTitle,
            kind: .calendarLinked,
            status: .open,
            priority: selectedPriority,
            dueDate: scheduledDateTime.isEmpty ? "Scheduled mock" : scheduledDateTime,
            dueTime: nil,
            linkedEventTitle: "Calendar handoff mock",
            linkedFileTitle: nil,
            notes: scheduledExtraInfo.isEmpty ? "Scheduled task mock. Future Calendar round-trip." : scheduledExtraInfo,
            isDone: false
        ))
        scheduledTitle = ""
        scheduledDateTime = ""
        scheduledExtraInfo = ""
        dismiss()
    }
}

struct PriorityPicker: View {
    @Binding var selection: TaskPriority

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(TaskPriority.allCases, id: \.self) { priority in
                    Button(priority.rawValue) { selection = priority }
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(selection == priority ? TARSUI.ColorToken.black : TARSUI.ColorToken.silver)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(selection == priority ? TARSUI.ColorToken.silver : TARSUI.ColorToken.surface3)
                        .clipShape(Capsule())
                        .buttonStyle(.plain)
                }
            }
        }
    }
}

struct PlaceholderLine: View {
    let label: String
    let value: String

    var body: some View {
        HStack {
            Text(label)
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(TARSUI.ColorToken.dimGray)
                .frame(width: 96, alignment: .leading)
            Text(value)
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(TARSUI.ColorToken.silver)
                .lineLimit(1)
            Spacer()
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
            .background(TARSUI.ColorToken.surface2)
            .clipShape(RoundedRectangle(cornerRadius: TARSUI.radius, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: TARSUI.radius, style: .continuous).stroke(TARSUI.ColorToken.dimGray.opacity(0.42), lineWidth: 1))
    }
}

struct TARSSectionHeader: View {
    let title: String
    let subtitle: String

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.system(size: 19, weight: .semibold))
                .foregroundStyle(TARSUI.ColorToken.white)
            if !subtitle.isEmpty {
                Text(subtitle)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(TARSUI.ColorToken.dimGray)
            }
        }
    }
}

extension TARSTaskItem {
    static let mockData: [TARSTaskItem] = [
        TARSTaskItem(id: UUID(), title: "Clean task UI", kind: .fairTodo, status: .open, priority: .medium, dueDate: nil, dueTime: nil, linkedEventTitle: nil, linkedFileTitle: nil, notes: "Fair To-Do exists only inside Tasks.", isDone: false),
        TARSTaskItem(id: UUID(), title: "Review dashboard layout", kind: .fairTodo, status: .inProgress, priority: .high, dueDate: nil, dueTime: nil, linkedEventTitle: nil, linkedFileTitle: nil, notes: "Check shell dashboard widgets.", isDone: false),
        TARSTaskItem(id: UUID(), title: "Prepare reader architecture", kind: .fairTodo, status: .open, priority: .medium, dueDate: nil, dueTime: nil, linkedEventTitle: "Reader planning", linkedFileTitle: "Reader notes", notes: "Future Database link placeholder.", isDone: false),
        TARSTaskItem(id: UUID(), title: "Test iPad portrait", kind: .calendarLinked, status: .open, priority: .high, dueDate: "Today", dueTime: "10:00", linkedEventTitle: "UI test block", linkedFileTitle: nil, notes: "Calendar-linked mock task.", isDone: false),
        TARSTaskItem(id: UUID(), title: "Check activity map", kind: .calendarLinked, status: .open, priority: .medium, dueDate: "Today", dueTime: "11:30", linkedEventTitle: "Dashboard review", linkedFileTitle: nil, notes: "Future generated from Calendar.", isDone: false),
        TARSTaskItem(id: UUID(), title: "Calendar planning review", kind: .calendarLinked, status: .inProgress, priority: .medium, dueDate: "Tomorrow", dueTime: "15:30", linkedEventTitle: "Planning review", linkedFileTitle: nil, notes: "Scheduled mock.", isDone: false),
        TARSTaskItem(id: UUID(), title: "Deadline sync pass", kind: .calendarLinked, status: .open, priority: .critical, dueDate: "Friday", dueTime: "17:00", linkedEventTitle: "Deadline pass", linkedFileTitle: nil, notes: "Scheduled mock.", isDone: false),
        TARSTaskItem(id: UUID(), title: "Database links draft", kind: .fairTodo, status: .waiting, priority: .low, dueDate: nil, dueTime: nil, linkedEventTitle: nil, linkedFileTitle: "Database README", notes: "Waiting / Later mock.", isDone: false),
        TARSTaskItem(id: UUID(), title: "Server sync design", kind: .fairTodo, status: .waiting, priority: .medium, dueDate: nil, dueTime: nil, linkedEventTitle: nil, linkedFileTitle: nil, notes: "Server sync will happen later through HTTPS API.", isDone: false),
        TARSTaskItem(id: UUID(), title: "Archive old checklist", kind: .fairTodo, status: .done, priority: .low, dueDate: nil, dueTime: nil, linkedEventTitle: nil, linkedFileTitle: nil, notes: "Done sample.", isDone: true)
    ]
}

extension Color {
    init(hex: String) {
        let value = UInt64(hex.hasPrefix("#") ? String(hex.dropFirst()) : hex, radix: 16) ?? 0
        self.init(.sRGB, red: Double((value >> 16) & 255) / 255, green: Double((value >> 8) & 255) / 255, blue: Double(value & 255) / 255, opacity: 1)
    }
}
