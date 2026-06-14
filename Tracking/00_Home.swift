
import SwiftUI
import Foundation
import UniformTypeIdentifiers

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
        static let mutedGreen = Color(hex: "#5E7A63")
        static let softAmber = Color(hex: "#9A7B4F")
        static let mutedRed = Color(hex: "#8A4F4F")
        static let slate = Color(hex: "#28313A")
    }
    static let spacing: CGFloat = 16
    static let smallSpacing: CGFloat = 8
    static let padding: CGFloat = 18
    static let radius: CGFloat = 22
    static let compactBreakpoint: CGFloat = 620
    static let tileMinWidth: CGFloat = 170
}

struct ShellAppearance: Equatable {
    var theme: String = "Graphite"
    var accent: String = "Silver"
    var scale: String = "Balanced"
    var radius: String = "22"

    var pageBackground: Color {
        switch theme {
        case "Warm Dark": return TARSUI.ColorToken.surface1
        case "Deep Black": return TARSUI.ColorToken.black
        case "Forest": return TARSUI.ColorToken.black
        case "Slate": return TARSUI.ColorToken.surface1
        default: return TARSUI.ColorToken.black
        }
    }
    var cardSurface: Color {
        switch theme {
        case "Silver": return TARSUI.ColorToken.surface3
        case "Warm Dark": return TARSUI.ColorToken.surface3
        case "Deep Black": return TARSUI.ColorToken.surface1
        case "Forest": return TARSUI.ColorToken.mutedGreen.opacity(0.18)
        case "Slate": return TARSUI.ColorToken.slate
        default: return TARSUI.ColorToken.surface2
        }
    }
    var accentColor: Color {
        switch accent {
        case "DimGray": return TARSUI.ColorToken.dimGray
        case "Soft Green": return TARSUI.ColorToken.mutedGreen
        case "Amber": return TARSUI.ColorToken.softAmber
        case "Red Muted": return TARSUI.ColorToken.mutedRed
        default: return TARSUI.ColorToken.silver
        }
    }
    var cornerRadius: CGFloat { CGFloat(Int(radius) ?? 22) }
}

private struct ShellAppearanceKey: EnvironmentKey {
    static let defaultValue = ShellAppearance()
}

extension EnvironmentValues {
    var shellAppearance: ShellAppearance {
        get { self[ShellAppearanceKey.self] }
        set { self[ShellAppearanceKey.self] = newValue }
    }
}

struct TARSCard<Content: View>: View {
    @Environment(\.shellAppearance) private var appearance
    let content: Content
    init(@ViewBuilder content: () -> Content) { self.content = content() }
    var body: some View {
        content
            .padding(TARSUI.padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(appearance.cardSurface)
            .clipShape(RoundedRectangle(cornerRadius: appearance.cornerRadius, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: appearance.cornerRadius, style: .continuous).stroke(TARSUI.ColorToken.dimGray.opacity(0.45), lineWidth: 1))
    }
}

struct TARSChip: View {
    @Environment(\.shellAppearance) private var appearance
    let title: String
    let isActive: Bool
    let action: () -> Void
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 13, weight: .semibold))
                .lineLimit(1)
                .foregroundStyle(isActive ? TARSUI.ColorToken.black : TARSUI.ColorToken.silver)
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(isActive ? appearance.accentColor : TARSUI.ColorToken.surface3)
                .clipShape(Capsule())
        }.buttonStyle(.plain)
    }
}

struct TARSSectionHeader: View {
    let title: String
    let subtitle: String
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title).font(.system(size: 19, weight: .semibold)).foregroundStyle(TARSUI.ColorToken.white)
            if !subtitle.isEmpty { Text(subtitle).font(.system(size: 14)).foregroundStyle(TARSUI.ColorToken.dimGray) }
        }
    }
}

struct TARSMetric: View {
    let value: String
    let label: String
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(value).font(.system(size: 20, weight: .semibold, design: .rounded)).foregroundStyle(TARSUI.ColorToken.white)
            Text(label).font(.system(size: 12, weight: .medium)).foregroundStyle(TARSUI.ColorToken.silver).lineLimit(1)
        }
        .padding(12)
        .background(TARSUI.ColorToken.surface3)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
}

struct TARSIconButton: View {
    let icon: String
    let action: () -> Void
    var body: some View {
        Button(action: action) {
            Image(systemName: icon)
                .foregroundStyle(TARSUI.ColorToken.silver)
                .frame(width: 38, height: 38)
                .background(TARSUI.ColorToken.surface3)
                .clipShape(Circle())
        }.buttonStyle(.plain)
    }
}

struct TARSRow: View {
    let icon: String
    let title: String
    let subtitle: String
    var body: some View {
        HStack(spacing: TARSUI.spacing) {
            Image(systemName: icon).foregroundStyle(TARSUI.ColorToken.silver).frame(width: 32, height: 32).background(TARSUI.ColorToken.surface4).clipShape(RoundedRectangle(cornerRadius: 10))
            VStack(alignment: .leading, spacing: 4) {
                Text(title).font(.system(size: 16, weight: .semibold)).foregroundStyle(TARSUI.ColorToken.white).lineLimit(1)
                Text(subtitle).font(.system(size: 13)).foregroundStyle(TARSUI.ColorToken.silver).lineLimit(1)
            }
            Spacer()
        }
    }
}

struct TARSPage<Content: View>: View {
    @Environment(\.shellAppearance) private var appearance
    let content: Content
    init(@ViewBuilder content: () -> Content) { self.content = content() }
    var body: some View {
        GeometryReader { proxy in
            let pad: CGFloat = proxy.size.width < TARSUI.compactBreakpoint ? 14 : 20
            let scaledPad = appearance.scale == "Spacious" ? pad + 6 : (appearance.scale == "Compact" ? max(10, pad - 4) : pad)
            ScrollView { content.padding(scaledPad).frame(maxWidth: 1050).frame(maxWidth: .infinity) }
                .background(appearance.pageBackground.ignoresSafeArea())
        }
    }
}

extension Color {
    init(hex: String) {
        let value = UInt64(hex.hasPrefix("#") ? String(hex.dropFirst()) : hex, radix: 16) ?? 0
        self.init(.sRGB, red: Double((value >> 16) & 255) / 255, green: Double((value >> 8) & 255) / 255, blue: Double(value & 255) / 255, opacity: 1)
    }
}

@main
struct ShellPrototypeApp: App { var body: some Scene { WindowGroup { RootView() } } }

enum ShellTab: Hashable { case home, settings }

struct RootView: View {
    @State private var tab: ShellTab = .home
    @State private var theme = "Graphite"
    @State private var accent = "Silver"
    @State private var scale = "Balanced"
    @State private var radius = "22"

    private var appearance: ShellAppearance { ShellAppearance(theme: theme, accent: accent, scale: scale, radius: radius) }

    var body: some View {
        TabView(selection: $tab) {
            NavigationStack { HomeDashboardView() }.tabItem { Label("Home", systemImage: "square.grid.2x2") }.tag(ShellTab.home)
            NavigationStack { SettingsView(theme: $theme, accent: $accent, scale: $scale, radius: $radius) }.tabItem { Label("Settings", systemImage: "gearshape") }.tag(ShellTab.settings)
        }
        .environment(\.shellAppearance, appearance)
        .tint(appearance.accentColor)
        .preferredColorScheme(.dark)
    }
}

struct WidgetGridPosition: Hashable {
    var x: Int
    var y: Int
}

struct WidgetGridSize: Hashable {
    var width: Int
    var height: Int
}

struct WidgetPlacement: Identifiable, Hashable {
    let id: UUID
    let tile: ShellDashboardTile
    let position: WidgetGridPosition
    let size: WidgetGridSize
}

enum WidgetSizeMode: String, CaseIterable, Hashable {
    case icon = "Icon"
    case small = "Small"
    case vertical = "Vertical"
    case horizontal = "Horizontal"
    case medium = "Medium"
    case large = "Large"

    var gridSize: WidgetGridSize {
        switch self {
        case .icon: return WidgetGridSize(width: 1, height: 1)
        case .small: return WidgetGridSize(width: 2, height: 2)
        case .vertical: return WidgetGridSize(width: 2, height: 4)
        case .horizontal: return WidgetGridSize(width: 4, height: 2)
        case .medium: return WidgetGridSize(width: 4, height: 4)
        case .large: return WidgetGridSize(width: 4, height: 6)
        }
    }
}

struct ShellDashboardTile: Identifiable, Hashable {
    let id: UUID
    var title: String
    var subtitle: String
    var icon: String
    var sizeMode: WidgetSizeMode
    var gridPosition: WidgetGridPosition?
    var order: Int

    static let samples: [ShellDashboardTile] = [
        ShellDashboardTile(id: UUID(), title: "Calendar", subtitle: "Today: 3 events", icon: "calendar", sizeMode: .small, gridPosition: nil, order: 0),
        ShellDashboardTile(id: UUID(), title: "Tasks", subtitle: "7 active", icon: "checklist", sizeMode: .small, gridPosition: nil, order: 1),
        ShellDashboardTile(id: UUID(), title: "Deadlines", subtitle: "4 tracked", icon: "hourglass", sizeMode: .small, gridPosition: nil, order: 2),
        ShellDashboardTile(id: UUID(), title: "Roadmap", subtitle: "Cases and execution plans", icon: "map", sizeMode: .small, gridPosition: nil, order: 3),
        ShellDashboardTile(id: UUID(), title: "Tracking", subtitle: "Habits and personal analytics", icon: "chart.line.uptrend.xyaxis", sizeMode: .small, gridPosition: nil, order: 4),
        ShellDashboardTile(id: UUID(), title: "Files", subtitle: "10 indexed files", icon: "folder", sizeMode: .small, gridPosition: nil, order: 5),
        ShellDashboardTile(id: UUID(), title: "Reader", subtitle: "Docs and knowledge", icon: "book.pages", sizeMode: .small, gridPosition: nil, order: 6),
        ShellDashboardTile(id: UUID(), title: "Chat", subtitle: "Server bridge", icon: "bubble.left.and.bubble.right", sizeMode: .small, gridPosition: nil, order: 7)
    ]
}

enum ShellModuleRoute: String, Identifiable {
    case roadmap
    case tracking

    var id: String { rawValue }
}

struct HomeDashboardView: View {
    @State private var tiles: [ShellDashboardTile] = ShellDashboardTile.samples
    @State private var activeModule: ShellModuleRoute?
    @State private var isEditingLayout = false
    @State private var selectedTileID: UUID?
    @State private var draggedTileID: UUID?

    var body: some View {
        TARSPage {
            VStack(alignment: .leading, spacing: TARSUI.spacing) {
                HStack {
                    Text("Dashboard")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(TARSUI.ColorToken.dimGray)
                    Spacer()
                    Button(isEditingLayout ? "Done" : "Edit") {
                        withAnimation(.easeInOut(duration: 0.18)) {
                            isEditingLayout.toggle()
                            if !isEditingLayout { selectedTileID = nil }
                        }
                    }
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(TARSUI.ColorToken.silver)
                    .buttonStyle(.plain)
                }

                ActivityMap()

                if isEditingLayout {
                    layoutControls
                }

                DashboardWidgetGrid(
                    tiles: tiles.sorted { left, right in left.order < right.order },
                    isEditing: isEditingLayout,
                    selectedTileID: selectedTileID,
                    draggedTileID: $draggedTileID,
                    tilesBinding: $tiles,
                    onSelect: { tile in
                        if isEditingLayout {
                            selectedTileID = tile.id
                        } else if tile.title == "Roadmap" {
                            activeModule = .roadmap
                        } else if tile.title == "Tracking" {
                            activeModule = .tracking
                        }
                    },
                    onMoveSelected: { position in
                        moveSelectedTile(to: position)
                    }
                )

                SystemSummaryPanel()
            }
        }
        .sheet(item: $activeModule) { route in
            switch route {
            case .roadmap:
                RoadmapPlaceholderView()
            case .tracking:
                TrackingPlaceholderView()
            }
        }
    }

    private var layoutControls: some View {
        TARSCard {
            VStack(alignment: .leading, spacing: 12) {
                if let selectedTile = selectedTile {
                    TARSSectionHeader(title: selectedTile.title, subtitle: "Select a widget, change size, or move it.")
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(WidgetSizeMode.allCases, id: \.self) { sizeMode in
                                TARSChip(title: sizeMode.rawValue, isActive: selectedTile.sizeMode == sizeMode) {
                                    updateSelectedTileSize(sizeMode)
                                }
                            }
                        }
                    }
                } else {
                    TARSSectionHeader(title: "Layout editing", subtitle: "Select a widget to resize or drag.")
                }
            }
        }
    }

    private var selectedTile: ShellDashboardTile? {
        guard let selectedTileID else { return nil }
        return tiles.first { tile in tile.id == selectedTileID }
    }

    private func updateSelectedTileSize(_ size: WidgetSizeMode) {
        guard let selectedTileID, let index = tiles.firstIndex(where: { tile in tile.id == selectedTileID }) else { return }
        tiles[index].sizeMode = size
    }

    private func moveSelectedTile(to position: WidgetGridPosition) {
        guard let selectedTileID, let index = tiles.firstIndex(where: { tile in tile.id == selectedTileID }) else { return }
        withAnimation(.easeInOut(duration: 0.18)) {
            tiles[index].gridPosition = position
        }
    }

    private func normalizeOrders() {
        for index in tiles.indices { tiles[index].order = index }
    }
}

struct ActivityDay: Identifiable, Hashable {
    let id = UUID()
    let dateLabel: String
    let completedTasks: Int
    let completedDeadlines: Int

    var total: Int {
        completedTasks + completedDeadlines
    }
}

struct ActivityMap: View {
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    private let weeks = 24
    private let daysPerWeek = 7
    private let spacing: CGFloat = 4
    private let labelHeight: CGFloat = 14
    private let lowActivityThreshold = 1
    private let mediumActivityThreshold = 2
    private let highActivityThreshold = 4
    private let monthLabels: [Int: String] = [0: "Apr", 4: "May", 8: "Jun", 13: "Jul"]

    // Future:
    // ActivityMap receives aggregated activity from
    // Tasks module and Tracking module.
    // Calendar events are intentionally excluded for now.
    private var days: [ActivityDay] {
        (0..<(weeks * daysPerWeek)).map { index in
            ActivityDay(
                dateLabel: "Day \(index + 1)",
                completedTasks: (index * 3 + index / 5) % 4,
                completedDeadlines: index % 9 == 0 ? 1 : 0
            )
        }
    }

    var body: some View {
        TARSCard {
            VStack(alignment: .leading, spacing: 8) {
                Text("Activity")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(TARSUI.ColorToken.dimGray)
                GeometryReader { proxy in
                    let availableWidth = proxy.size.width
                    let rawCellSize = floor((availableWidth - CGFloat(weeks - 1) * spacing) / CGFloat(weeks))
                    let shouldScroll = rawCellSize < 12
                    let cellSize = shouldScroll ? (horizontalSizeClass == .compact ? 13 : 16) : min(horizontalSizeClass == .compact ? 14 : 20, max(12, rawCellSize))
                    let columnSpacing = shouldScroll || weeks <= 1 ? spacing : max(spacing, (availableWidth - CGFloat(weeks) * cellSize) / CGFloat(weeks - 1))
                    let contentWidth = shouldScroll ? CGFloat(weeks) * cellSize + CGFloat(weeks - 1) * spacing : availableWidth
                    let mapHeight = CGFloat(daysPerWeek) * cellSize + CGFloat(daysPerWeek - 1) * spacing
                    let monthLabelWidth = max(34, cellSize * 4)

                    ScrollView(.horizontal, showsIndicators: false) {
                        VStack(alignment: .leading, spacing: 5) {
                            ZStack(alignment: .leading) {
                                ForEach(Array(monthLabels.keys).sorted(), id: \.self) { week in
                                    Text(monthLabels[week] ?? "")
                                        .font(.system(size: 10, weight: .medium))
                                        .foregroundStyle(TARSUI.ColorToken.dimGray)
                                        .lineLimit(1)
                                        .frame(width: monthLabelWidth, height: labelHeight, alignment: .leading)
                                        .offset(x: CGFloat(week) * (cellSize + columnSpacing))
                                }
                            }
                            .frame(width: contentWidth, height: labelHeight, alignment: .leading)
                            HStack(alignment: .top, spacing: columnSpacing) {
                                ForEach(0..<weeks, id: \.self) { week in
                                    VStack(spacing: spacing) {
                                        ForEach(0..<daysPerWeek, id: \.self) { day in
                                            let activityDay = days[week * daysPerWeek + day]
                                            RoundedRectangle(cornerRadius: 3, style: .continuous)
                                                .fill(activityColor(activityDay))
                                                .frame(width: cellSize, height: cellSize)
                                                .accessibilityLabel(activityDay.dateLabel)
                                        }
                                    }
                                    .frame(width: cellSize)
                                }
                            }
                            .frame(height: mapHeight, alignment: .top)
                        }
                        .frame(width: contentWidth, alignment: .leading)
                    }
                }
                .frame(height: horizontalSizeClass == .compact ? 134 : 184)
            }
        }
    }

    private func activityColor(_ day: ActivityDay) -> Color {
        if day.total >= highActivityThreshold { return TARSUI.ColorToken.mutedGreen }
        if day.total >= mediumActivityThreshold { return TARSUI.ColorToken.mutedGreen.opacity(0.65) }
        if day.total >= lowActivityThreshold { return TARSUI.ColorToken.mutedGreen.opacity(0.35) }
        return TARSUI.ColorToken.surface4
    }
}

struct DashboardWidgetGrid: View {
    let tiles: [ShellDashboardTile]
    let isEditing: Bool
    let selectedTileID: UUID?
    @Binding var draggedTileID: UUID?
    @Binding var tilesBinding: [ShellDashboardTile]
    let onSelect: (ShellDashboardTile) -> Void
    let onMoveSelected: (WidgetGridPosition) -> Void

    private let spacing: CGFloat = 8

    var body: some View {
        GeometryReader { proxy in
            let columns = gridColumns(for: proxy.size.width)
            let cellSize = floor((proxy.size.width - spacing * CGFloat(columns - 1)) / CGFloat(columns))
            let layoutTiles = orderedTilesForLayout
            let placements = placeTiles(layoutTiles, columns: columns)
            let rows = max(4, (placements.map { placement in placement.position.y + placement.size.height }.max() ?? 4))
            let gridHeight = CGFloat(rows) * cellSize + CGFloat(max(0, rows - 1)) * spacing

            ZStack(alignment: .topLeading) {
                if isEditing {
                    editGridCells(columns: columns, rows: rows, cellSize: cellSize)
                }

                ForEach(placements) { placement in
                    Button { onSelect(placement.tile) } label: {
                        DashboardTile(tile: placement.tile, isEditing: isEditing, isSelected: selectedTileID == placement.tile.id)
                    }
                    .buttonStyle(.plain)
                    .frame(
                        width: CGFloat(placement.size.width) * cellSize + CGFloat(placement.size.width - 1) * spacing,
                        height: CGFloat(placement.size.height) * cellSize + CGFloat(placement.size.height - 1) * spacing
                    )
                    .offset(
                        x: CGFloat(placement.position.x) * (cellSize + spacing),
                        y: CGFloat(placement.position.y) * (cellSize + spacing)
                    )
                    .zIndex(selectedTileID == placement.tile.id ? 2 : 1)
                    .onDrag {
                        if isEditing { draggedTileID = placement.tile.id }
                        return NSItemProvider(object: placement.tile.id.uuidString as NSString)
                    }
                    .onDrop(of: [.text], delegate: TileDropDelegate(tile: placement.tile, tiles: $tilesBinding, draggedTileID: $draggedTileID))
                }
            }
            .frame(width: proxy.size.width, height: gridHeight, alignment: .topLeading)
        }
        .frame(height: estimatedHeight)
    }

    private var orderedTilesForLayout: [ShellDashboardTile] {
        tiles.sorted { left, right in
            if left.id == selectedTileID { return true }
            if right.id == selectedTileID { return false }
            return left.order < right.order
        }
    }

    private var estimatedHeight: CGFloat {
        let totalArea = tiles.reduce(0) { partial, tile in partial + tile.sizeMode.gridSize.width * tile.sizeMode.gridSize.height }
        let compactRows = max(4, Int(ceil(Double(totalArea) / 4.0)) + 3)
        return CGFloat(compactRows) * 72
    }

    private func gridColumns(for width: CGFloat) -> Int {
        if width < 430 { return 4 }
        if width < 760 { return 6 }
        return 8
    }

    @ViewBuilder private func editGridCells(columns: Int, rows: Int, cellSize: CGFloat) -> some View {
        ForEach(0..<(columns * rows), id: \.self) { index in
            let x = index % columns
            let y = index / columns
            RoundedRectangle(cornerRadius: 6, style: .continuous)
                .stroke(TARSUI.ColorToken.dimGray.opacity(0.18), lineWidth: 1)
                .background(TARSUI.ColorToken.surface1.opacity(0.18))
                .frame(width: cellSize, height: cellSize)
                .offset(x: CGFloat(x) * (cellSize + spacing), y: CGFloat(y) * (cellSize + spacing))
                .contentShape(Rectangle())
                .onTapGesture {
                    if selectedTileID != nil {
                        onMoveSelected(WidgetGridPosition(x: x, y: y))
                    }
                }
        }
    }

    private func placeTiles(_ source: [ShellDashboardTile], columns: Int) -> [WidgetPlacement] {
        var occupied = Set<WidgetGridPosition>()
        var placements: [WidgetPlacement] = []

        for tile in source {
            let size = normalizedSize(tile.sizeMode.gridSize, columns: columns)
            let preferred = tile.gridPosition
            let position: WidgetGridPosition
            if let preferred, isFree(position: preferred, size: size, columns: columns, occupied: occupied) {
                position = preferred
            } else {
                position = firstFreePosition(size: size, columns: columns, occupied: occupied)
            }
            mark(position: position, size: size, occupied: &occupied)
            placements.append(WidgetPlacement(id: tile.id, tile: tile, position: position, size: size))
        }

        return placements.sorted { left, right in
            if left.position.y == right.position.y { return left.position.x < right.position.x }
            return left.position.y < right.position.y
        }
    }

    private func normalizedSize(_ size: WidgetGridSize, columns: Int) -> WidgetGridSize {
        WidgetGridSize(width: min(size.width, columns), height: size.height)
    }

    private func firstFreePosition(size: WidgetGridSize, columns: Int, occupied: Set<WidgetGridPosition>) -> WidgetGridPosition {
        var y = 0
        while y < 100 {
            for x in 0...max(0, columns - size.width) {
                let position = WidgetGridPosition(x: x, y: y)
                if isFree(position: position, size: size, columns: columns, occupied: occupied) {
                    return position
                }
            }
            y += 1
        }
        return WidgetGridPosition(x: 0, y: y)
    }

    private func isFree(position: WidgetGridPosition, size: WidgetGridSize, columns: Int, occupied: Set<WidgetGridPosition>) -> Bool {
        guard position.x >= 0, position.y >= 0, position.x + size.width <= columns else { return false }
        for y in position.y..<(position.y + size.height) {
            for x in position.x..<(position.x + size.width) {
                if occupied.contains(WidgetGridPosition(x: x, y: y)) { return false }
            }
        }
        return true
    }

    private func mark(position: WidgetGridPosition, size: WidgetGridSize, occupied: inout Set<WidgetGridPosition>) {
        for y in position.y..<(position.y + size.height) {
            for x in position.x..<(position.x + size.width) {
                occupied.insert(WidgetGridPosition(x: x, y: y))
            }
        }
    }
}

struct DashboardTile: View {
    @Environment(\.shellAppearance) private var appearance
    let tile: ShellDashboardTile
    let isEditing: Bool
    let isSelected: Bool

    var body: some View {
        TARSCard {
            ZStack(alignment: .topTrailing) {
                widgetContent(for: tile)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                    .scaleEffect(isSelected ? 0.985 : 1)
                    .opacity(isEditing && !isSelected ? 0.88 : 1)

                if isEditing {
                    Image(systemName: "line.3.horizontal")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(TARSUI.ColorToken.silver)
                        .padding(6)
                        .background(TARSUI.ColorToken.surface4)
                        .clipShape(Circle())
                }
            }
        }
        .overlay(
            RoundedRectangle(cornerRadius: appearance.cornerRadius, style: .continuous)
                .stroke(isSelected ? appearance.accentColor : Color.clear, lineWidth: 2)
        )
    }

    @ViewBuilder private func widgetContent(for tile: ShellDashboardTile) -> some View {
        switch tile.sizeMode {
        case .icon:
            VStack { Spacer(); tileIcon(size: 24); Spacer() }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        case .small:
            VStack(alignment: .leading, spacing: 8) {
                tileIcon(size: 30)
                Spacer(minLength: 0)
                Text(tile.title)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(TARSUI.ColorToken.white)
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
            }
        case .vertical:
            VStack(alignment: .leading, spacing: 8) {
                tileIcon(size: 28)
                Spacer(minLength: 6)
                Text(tile.title).font(.headline).foregroundStyle(TARSUI.ColorToken.white).lineLimit(1)
                Text(verticalText).font(.caption.weight(.semibold)).foregroundStyle(appearance.accentColor).lineLimit(2)
            }
        case .horizontal:
            HStack(spacing: 14) {
                tileIcon(size: 30)
                VStack(alignment: .leading, spacing: 4) {
                    Text(tile.title).font(.headline).foregroundStyle(TARSUI.ColorToken.white).lineLimit(1)
                    Text(horizontalText).font(.caption).foregroundStyle(TARSUI.ColorToken.silver).lineLimit(2)
                }
                Spacer()
            }
        case .medium:
            VStack(alignment: .leading, spacing: 9) {
                Text(tile.title).font(.headline).foregroundStyle(TARSUI.ColorToken.white).lineLimit(1)
                Text(tile.subtitle).font(.caption).foregroundStyle(TARSUI.ColorToken.silver).lineLimit(2)
                Spacer(minLength: 6)
                Text(mediumMetric).font(.system(size: 18, weight: .semibold, design: .rounded)).foregroundStyle(appearance.accentColor)
                Text(mediumLine).font(.system(size: 12, weight: .semibold)).foregroundStyle(TARSUI.ColorToken.silver).lineLimit(1)
            }
        case .large:
            VStack(alignment: .leading, spacing: 10) {
                Text(tile.title).font(.headline).foregroundStyle(TARSUI.ColorToken.white).lineLimit(1)
                Text(tile.subtitle).font(.caption).foregroundStyle(TARSUI.ColorToken.silver).lineLimit(2)
                Divider().overlay(TARSUI.ColorToken.dimGray.opacity(0.6))
                ForEach(extraLines, id: \.self) { line in
                    Text(line).font(.system(size: 12, weight: .semibold)).foregroundStyle(appearance.accentColor).lineLimit(1)
                }
                Spacer(minLength: 0)
            }
        }
    }

    private var verticalText: String {
        switch tile.title {
        case "Calendar": return "3 events"
        case "Tasks": return "7 active"
        case "Deadlines": return "4 tracked"
        case "Roadmap": return "Cases"
        case "Tracking": return "Habits"
        case "Files": return "10 files"
        case "Reader": return "Markdown"
        case "Chat": return "Bridge"
        default: return tile.subtitle
        }
    }

    private var horizontalText: String {
        switch tile.title {
        case "Calendar": return "Today: 3 events"
        case "Tasks": return "7 active · 2 urgent"
        case "Deadlines": return "1 critical · 4 tracked"
        case "Roadmap": return "Cases · Plans · Milestones"
        case "Tracking": return "Habits · Mind · Mood"
        case "Files": return "10 indexed · 2 pending"
        case "Reader": return "Markdown · Canvas · Docs"
        case "Chat": return "Server bridge mock"
        default: return tile.subtitle
        }
    }

    private var mediumMetric: String {
        switch tile.title {
        case "Calendar": return "Today"
        case "Tasks": return "7 / 2"
        case "Deadlines": return "64%"
        case "Roadmap": return "3 stages"
        case "Tracking": return "Mood 7/10"
        case "Files": return "Recent"
        case "Reader": return "Docs"
        case "Chat": return "Offline"
        default: return "Mock"
        }
    }

    private var mediumLine: String {
        switch tile.title {
        case "Calendar": return "Next 15:30 review"
        case "Tasks": return "active / urgent mock"
        case "Deadlines": return "progress mock"
        case "Roadmap": return "milestones mock"
        case "Tracking": return "habit/mood mock"
        case "Files": return "recent files mock"
        case "Reader": return "recent docs mock"
        case "Chat": return "status mock"
        default: return "runtime widget"
        }
    }

    private var extraLines: [String] {
        switch tile.title {
        case "Calendar": return ["Mini calendar mock", "Today 3 events", "Next 15:30 review"]
        case "Tasks": return ["Mini task list mock", "2 urgent", "7 active"]
        case "Deadlines": return ["Deadline list mock", "1 critical", "4 tracked"]
        case "Roadmap": return ["Cases", "Plans", "Milestones", "Dependencies", "Timeline"]
        case "Tracking": return ["Habits", "Mood", "Mind", "Progress", "Statistics"]
        case "Files": return ["File index mock", "10 indexed", "2 pending"]
        case "Reader": return ["Reader workspace mock", "Markdown", "Canvas", "Docs"]
        case "Chat": return ["Assistant bridge mock", "Bridge not connected"]
        default: return ["Runtime widget mock"]
        }
    }

    private func tileIcon(size: CGFloat) -> some View {
        Image(systemName: tile.icon)
            .font(.system(size: size, weight: .semibold))
            .foregroundStyle(appearance.accentColor)
    }
}

struct TileDropDelegate: DropDelegate {
    let tile: ShellDashboardTile
    @Binding var tiles: [ShellDashboardTile]
    @Binding var draggedTileID: UUID?

    func dropEntered(info: DropInfo) {
        guard let draggedTileID, draggedTileID != tile.id,
              let from = tiles.firstIndex(where: { item in item.id == draggedTileID }),
              let to = tiles.firstIndex(where: { item in item.id == tile.id }) else { return }
        withAnimation(.easeInOut(duration: 0.18)) {
            let moved = tiles.remove(at: from)
            tiles.insert(moved, at: to)
            normalizeOrders()
        }
    }

    func performDrop(info: DropInfo) -> Bool {
        draggedTileID = nil
        normalizeOrders()
        return true
    }

    private func normalizeOrders() {
        for index in tiles.indices { tiles[index].order = index }
    }
}

struct SystemSummaryPanel: View {
    var body: some View {
        TARSCard {
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 190), spacing: 10)], spacing: 10) {
                SummaryGroup(title: "System", values: ["Local ready", "Server off", "Sync idle"])
                SummaryGroup(title: "Data", values: ["3 events", "7 tasks", "10 files", "2 pending"])
            }
        }
    }
}

struct SummaryGroup: View {
    let title: String
    let values: [String]

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title).font(.caption.weight(.semibold)).foregroundStyle(TARSUI.ColorToken.dimGray)
            Text(values.joined(separator: " · "))
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(TARSUI.ColorToken.silver)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

// Future module.
// Will become project decomposition and execution planning system.
// Roadmap will receive data from Tasks, Calendar, Reader, Files, and Tracking.
struct RoadmapPlaceholderView: View {
    private let sections = ["Projects", "Cases", "Goals", "Milestones", "Dependencies", "Timeline", "Execution Plan", "Knowledge Links", "Notes", "Status"]

    var body: some View {
        TARSPage {
            VStack(alignment: .leading, spacing: 16) {
                TARSSectionHeader(title: "Roadmap", subtitle: "Future planning module")
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 150), spacing: 12)], spacing: 12) {
                    ForEach(sections, id: \.self) { section in
                        MockModuleCard(title: section)
                    }
                }
                TARSCard {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Roadmap module is not implemented yet.")
                            .font(.headline)
                            .foregroundStyle(TARSUI.ColorToken.white)
                        Button("Coming soon") { }
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(TARSUI.ColorToken.silver)
                            .buttonStyle(.plain)
                    }
                }
            }
        }
    }
}

// Future module.
// Will aggregate personal analytics, habits, routines, mood, mind tracker and statistics.
// Tracking will receive data from Tasks, Deadlines, Roadmap, Reader, Calendar, and ActivityMap.
struct TrackingPlaceholderView: View {
    private let sections = ["Habits", "Mind Tracker", "Mood Tracker", "Health", "Focus", "Study", "Workout", "Reading", "Meditation", "Sleep", "Statistics", "Daily Review", "Weekly Review", "Monthly Review", "Streaks", "Progress", "Goals", "Activity", "Dashboard"]

    var body: some View {
        TARSPage {
            VStack(alignment: .leading, spacing: 16) {
                TARSSectionHeader(title: "Tracking", subtitle: "Future personal tracking module")
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 150), spacing: 12)], spacing: 12) {
                    ForEach(sections, id: \.self) { section in
                        MockModuleCard(title: section)
                    }
                }
                TARSCard {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Tracking module is not implemented yet.")
                            .font(.headline)
                            .foregroundStyle(TARSUI.ColorToken.white)
                        Button("Coming soon") { }
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(TARSUI.ColorToken.silver)
                            .buttonStyle(.plain)
                    }
                }
            }
        }
    }
}

struct MockModuleCard: View {
    let title: String

    var body: some View {
        TARSCard {
            HStack(spacing: 10) {
                Circle()
                    .fill(TARSUI.ColorToken.silver.opacity(0.18))
                    .frame(width: 8, height: 8)
                Text(title)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(TARSUI.ColorToken.silver)
                    .lineLimit(1)
            }
        }
    }
}

// In the future, Dashboard becomes the main state aggregator for the TARS system.

struct SettingsView: View {
    @Binding var theme: String
    @Binding var accent: String
    @Binding var scale: String
    @Binding var radius: String

    var body: some View {
        TARSPage {
            VStack(alignment: .leading, spacing: 16) {
                SettingsSection(title: "Operator", rows: [("Operator", "Local user"), ("Device", "iPad prototype"), ("Workspace", "TARS Dashboard")], open: true)
                SettingsSection(title: "Server & Sync", rows: [("Server URL", "https://your-domain.example"), ("Transport", "HTTPS API"), ("Auth", "not configured")])
                SettingsSection(title: "Local Storage", rows: [("Local cache", "ready"), ("Indexed files", "mock count"), ("Backup", "not selected")])
                TARSCard {
                    VStack(alignment: .leading, spacing: 12) {
                        TARSSectionHeader(title: "Appearance", subtitle: "Applies to the whole shell runtime mock")
                        ChipRow(options: ["Graphite", "Silver", "Warm Dark", "Deep Black", "Forest", "Slate"], selection: $theme)
                        ChipRow(options: ["Silver", "DimGray", "Soft Green", "Amber", "Red Muted"], selection: $accent)
                        ChipRow(options: ["Compact", "Balanced", "Spacious"], selection: $scale)
                        ChipRow(options: ["18", "22", "26"], selection: $radius)
                        AppearancePreview(theme: theme, accent: accent, radius: radius)
                    }
                }
                SettingsSection(title: "Editor", rows: [("Markdown", "Read"), ("Canvas", "View"), ("Fullscreen", "enabled")])
                SettingsSection(title: "Diagnostics", rows: [("Product", "TARS"), ("Description", "Personal Data OS"), ("Release", "Shell prototype v0.1"), ("Runtime", "local mock")])
            }
        }
    }
}

struct SettingsSection: View {
    let title: String
    let rows: [(String,String)]
    @State private var expanded: Bool

    init(title: String, rows: [(String,String)], open: Bool = false) {
        self.title = title
        self.rows = rows
        _expanded = State(initialValue: open)
    }

    var body: some View {
        TARSCard {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text(title).font(.headline).foregroundStyle(TARSUI.ColorToken.white)
                    Spacer()
                    Image(systemName: expanded ? "chevron.down" : "chevron.right")
                        .foregroundStyle(TARSUI.ColorToken.silver)
                }
                if expanded {
                    ForEach(rows.indices, id: \.self) { index in
                        Text("\(rows[index].0): \(rows[index].1)")
                            .font(.subheadline)
                            .foregroundStyle(TARSUI.ColorToken.silver)
                    }
                }
            }
            .contentShape(Rectangle())
            .onTapGesture { expanded.toggle() }
        }
    }
}

struct ChipRow: View {
    let options: [String]
    @Binding var selection: String
    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack {
                ForEach(options, id: \.self) { option in
                    TARSChip(title: option, isActive: selection == option) { selection = option }
                }
            }
        }
    }
}

struct AppearancePreview: View {
    let theme: String
    let accent: String
    let radius: String
    var body: some View {
        Text("Applied to shell")
            .foregroundStyle(TARSUI.ColorToken.white)
            .padding(18)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(theme == "Warm Dark" ? TARSUI.ColorToken.surface5 : TARSUI.ColorToken.surface1)
            .clipShape(RoundedRectangle(cornerRadius: CGFloat(Int(radius) ?? 22)))
    }
}
