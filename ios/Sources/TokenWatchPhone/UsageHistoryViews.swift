import Charts
import SwiftUI
import TokenWatchCore

private let historyEmptyText = "History builds up on your Mac: a point every hour, or whenever usage moves by 1%."

struct HistoryRangePicker: View {
    @Binding var selection: UsageHistoryRange
    var ranges: [UsageHistoryRange] = UsageHistoryRange.allCases
    var color: Color = .white

    var body: some View {
        HStack(spacing: 0) {
            ForEach(ranges) { range in
                Button { selection = range } label: {
                    Text(range.label)
                        .font(.system(size: 12, weight: selection == range ? .bold : .regular))
                        .frame(maxWidth: .infinity, minHeight: 44)
                        .background(selection == range ? color.opacity(0.18) : .clear)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("History range \(range.label)")
                .accessibilityAddTraits(selection == range ? .isSelected : [])
                .accessibilityIdentifier("history-range-\(range.rawValue)")
            }
        }
        .foregroundStyle(color)
        .overlay(Rectangle().stroke(color.opacity(0.3), lineWidth: 1))
    }
}

/// Holds the scrubbed time outside the chart's view so that moving a finger redraws only the
/// overlay that reads it, never the chart itself.
@MainActor private final class HistorySelection: ObservableObject {
    @Published var date: Date?
}

private extension UsageHistoryProjection {
    var isTrend: Bool { method == "trend" }
    var stroke: StrokeStyle { StrokeStyle(lineWidth: 2, lineCap: .round, dash: isTrend ? [0.5, 5] : [6, 5]) }
    var ink: Color { isTrend ? Palette.reset : .white.opacity(0.9) }
}

/// One series: runs of readings over a shared fixed-gradient fill, labelled projections beneath,
/// and a scrubber whose state never invalidates the chart.
struct UsageHistoryChart: View {
    let series: UsageHistorySeries
    let domain: ClosedRange<Date>
    let now: Date
    let surface: Color
    @State private var selection = HistorySelection()

    private var accessibilitySummary: String {
        let reset = series.current.resetsAt.map { "Resets " + $0.formatted(date: .abbreviated, time: .shortened) } ?? "No reset time"
        let projections = series.projections.map { $0.summary(kind: series.kind, reset: series.current.resetsAt) }
        return (["\(series.providerName) \(series.label), current \(UsageText.percentage(series.current.used)) percent", reset]
            + (projections.isEmpty ? [series.noProjectionReason] : projections)).joined(separator: ". ")
    }

    private var resetText: String {
        series.current.resetsAt.map { "Resets " + $0.formatted(.dateTime.weekday(.abbreviated).day().month(.abbreviated).hour().minute()) }
            ?? "No reset time"
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .firstTextBaseline) {
                VStack(alignment: .leading, spacing: 3) {
                    Text(series.label).font(.system(size: 16, weight: .semibold))
                    Text(resetText).font(.system(size: 11)).foregroundStyle(.white.opacity(0.8))
                }
                Spacer()
                Text(UsageText.percentage(series.current.used) + "%")
                    .font(.system(size: 24, weight: .medium))
            }
            chart
                .frame(height: 200)
                .accessibilityLabel(accessibilitySummary)
                .accessibilityIdentifier("history-chart-\(series.id)")
            projectionRows
        }
        .foregroundStyle(.white)
        .padding(.vertical, 10)
    }

    @ViewBuilder private var projectionRows: some View {
        if series.projections.isEmpty {
            if series.current.resetsAt != nil {
                Text(series.noProjectionReason).font(.system(size: 12)).foregroundStyle(.white.opacity(0.8))
            }
        } else {
            Grid(alignment: .topLeading, horizontalSpacing: 10, verticalSpacing: 6) {
                ForEach(series.projections, id: \.method) { projection in
                    GridRow {
                        Path { path in
                            path.move(to: CGPoint(x: 1, y: 7))
                            path.addLine(to: CGPoint(x: 25, y: 7))
                        }
                        .stroke(projection.ink, style: projection.stroke)
                        .frame(width: 26, height: 14)
                        .accessibilityHidden(true)
                        Text(projection.label(kind: series.kind)).font(.system(size: 11, weight: .semibold))
                        Text(projection.outcome(reset: series.current.resetsAt))
                            .font(.system(size: 11)).foregroundStyle(.white.opacity(0.8))
                            .fixedSize(horizontal: false, vertical: true)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
            }
        }
    }

    private var chart: some View {
        let points = series.plottedLine
        let runs = series.segments.map(UsageHistorySeries.simplified)
        let lineWidth = runs.count > 60 ? 1.25 : 2.0
        let top = max(100, points.map(\.used).max() ?? 100) * 1.09
        let ticks = HistoryAxis.ticks(in: domain)
        let axisFormat = HistoryAxis.format(span: domain.upperBound.timeIntervalSince(domain.lowerBound))
        let selection = selection
        return Chart {
            RectangleMark(xStart: .value("Now", now), xEnd: .value("End", domain.upperBound))
                .foregroundStyle(.white.opacity(0.06))
            RuleMark(y: .value("Limit", 100))
                .foregroundStyle(.white.opacity(0.6))
                .lineStyle(StrokeStyle(lineWidth: 1, dash: [6, 4]))
            if let reset = series.current.resetsAt, reset > now, domain.contains(reset) {
                RuleMark(x: .value("Reset", reset))
                    .foregroundStyle(.white.opacity(0.5))
                    .lineStyle(StrokeStyle(lineWidth: 1))
            }
            ForEach(Array(runs.enumerated()), id: \.offset) { index, run in
                if run.count == 1 {
                    PointMark(x: .value("Time", run[0].t), y: .value("Usage", run[0].used))
                        .foregroundStyle(.white).symbolSize(9)
                } else {
                    ForEach(Array(run.enumerated()), id: \.offset) { _, point in
                        AreaMark(x: .value("Time", point.t), y: .value("Usage", point.used),
                                 series: .value("Window", "window \(index)"), stacking: .unstacked)
                            .foregroundStyle(LinearGradient(colors: [.white.opacity(0.28), .white.opacity(0.04)],
                                                            startPoint: .top, endPoint: .bottom))
                            .alignsMarkStylesWithPlotArea()
                        LineMark(x: .value("Time", point.t), y: .value("Usage", point.used),
                                 series: .value("Window", "window \(index)"))
                            .foregroundStyle(.white)
                            .lineStyle(StrokeStyle(lineWidth: lineWidth, lineCap: .round, lineJoin: .round))
                    }
                }
            }
            ForEach(series.projections, id: \.method) { projection in
                ForEach(Array(projection.clipped(to: domain.upperBound).enumerated()), id: \.offset) { _, point in
                    LineMark(x: .value("Time", point.t), y: .value("Usage", point.used),
                             series: .value("Window", "projection \(projection.method)"))
                        .foregroundStyle(projection.ink).lineStyle(projection.stroke)
                }
            }
            PointMark(x: .value("Time", series.current.t), y: .value("Usage", series.current.used))
                .symbol { HistoryMarker(surface: surface) }
        }
        .chartXScale(domain: domain)
        .chartYScale(domain: 0...top)
        .chartXSelection(value: Binding(get: { selection.date }, set: { selection.date = $0 }))
        .chartLegend(.hidden)
        .chartXAxis {
            AxisMarks(values: ticks) { _ in
                AxisTick(length: 4, stroke: StrokeStyle(lineWidth: 1)).foregroundStyle(.white.opacity(0.5))
                AxisValueLabel(format: axisFormat, collisionResolution: .greedy)
                    .font(.system(size: 10)).foregroundStyle(.white.opacity(0.9))
            }
        }
        .chartYAxis {
            AxisMarks(values: [0, 25, 50, 75, 100]) { value in
                AxisGridLine(stroke: StrokeStyle(lineWidth: 1)).foregroundStyle(.white.opacity(value.index == 4 ? 0 : 0.15))
                AxisValueLabel {
                    if let percent = value.as(Int.self), percent % 50 == 0 {
                        Text("\(percent)%").font(.system(size: 10)).foregroundStyle(.white.opacity(0.9))
                    }
                }
            }
        }
        .chartOverlay { proxy in
            GeometryReader { geometry in
                if let frame = proxy.plotFrame {
                    let plot = geometry[frame]
                    resetLabel(proxy, plot: plot)
                    HistoryScrubber(selection: selection, points: points, proxy: proxy, plot: plot, surface: surface)
                }
            }
            .allowsHitTesting(false)
        }
    }

    /// Names the reset line on whichever side has room, inside the headroom above the limit.
    @ViewBuilder private func resetLabel(_ proxy: ChartProxy, plot: CGRect) -> some View {
        if let reset = series.current.resetsAt, reset > now, domain.contains(reset), let x = proxy.position(forX: reset) {
            let leftOfLine = x > plot.width / 2
            Text("Reset").font(.system(size: 10)).foregroundStyle(.white.opacity(0.9))
                .fixedSize()
                .frame(width: max(0, leftOfLine ? x - 5 : plot.width - x - 5), alignment: leftOfLine ? .trailing : .leading)
                .offset(x: plot.minX + (leftOfLine ? 0 : x + 5), y: plot.minY)
        }
    }
}

/// The current reading: a solid dot with a ring in the colour of the surface behind the chart.
private struct HistoryMarker: View {
    let surface: Color
    var body: some View {
        Circle().fill(.white).frame(width: 8, height: 8)
            .padding(2).background(Circle().fill(surface))
    }
}

/// Crosshair, ringed marker and tooltip for the reading nearest the scrubbed time. It owns the
/// observation of the selection, so the chart beneath is not evaluated again as it moves.
private struct HistoryScrubber: View {
    @ObservedObject var selection: HistorySelection
    let points: [UsageHistoryPoint]
    let proxy: ChartProxy
    let plot: CGRect
    let surface: Color

    private let tooltipWidth: CGFloat = 112

    var body: some View {
        if let date = selection.date,
           let point = points.min(by: { abs($0.t.timeIntervalSince(date)) < abs($1.t.timeIntervalSince(date)) }),
           let x = proxy.position(forX: point.t), let y = proxy.position(forY: point.used) {
            let right = x + 12
            let tooltipX = right + tooltipWidth <= plot.width ? right : max(0, x - 12 - tooltipWidth)
            ZStack(alignment: .topLeading) {
                Rectangle().fill(.white.opacity(0.7)).frame(width: 1, height: plot.height)
                    .offset(x: plot.minX + x - 0.5, y: plot.minY)
                HistoryMarker(surface: surface).offset(x: plot.minX + x - 6, y: plot.minY + y - 6)
                VStack(alignment: .leading, spacing: 1) {
                    Text(point.used.formatted(.number.precision(.fractionLength(0...1))) + "%").font(.system(size: 14, weight: .semibold))
                    Text(point.t.formatted(.dateTime.weekday(.abbreviated).day().month(.abbreviated).hour().minute()))
                        .font(.system(size: 11)).foregroundStyle(Palette.muted)
                        .lineLimit(1).minimumScaleFactor(0.8)
                }
                .foregroundStyle(Palette.ink)
                .padding(.horizontal, 8).padding(.vertical, 6)
                .frame(width: tooltipWidth, alignment: .leading)
                .background(Palette.paper)
                .offset(x: plot.minX + tooltipX, y: plot.minY)
            }
        }
    }
}

/// Shared loading, stale-data and empty states for provider and all-provider history.
struct HistoryContentView: View {
    @ObservedObject var store: UsageStore
    let range: UsageHistoryRange
    var provider: String?
    var grouped = false
    @State private var visibilityID = UUID()

    private var visibleSeries: [UsageHistorySeries] {
        (store.history[range]?.series ?? []).filter { provider == nil || $0.provider == provider }
    }

    private var providerKeys: [String] {
        var seen = Set<String>()
        return visibleSeries.compactMap { seen.insert($0.provider).inserted ? $0.provider : nil }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            if store.historyLoading.contains(range) && store.history[range] == nil {
                HStack(spacing: 10) { ProgressView(); Text("Loading history…").font(.system(size: 12)) }
            }
            if let message = store.historyErrors[range] {
                Text(message).font(.system(size: 12)).fixedSize(horizontal: false, vertical: true)
            }
            if let history = store.history[range] {
                if store.historyErrors[range] != nil || !store.isReachable {
                    Text("Last updated " + history.generatedAt.formatted(date: .abbreviated, time: .shortened))
                        .font(.system(size: 11, design: .monospaced))
                }
                if visibleSeries.isEmpty {
                    Text(historyEmptyText).font(.system(size: 13)).lineSpacing(4)
                } else {
                    TimelineView(.periodic(from: .now, by: 60)) { timeline in
                        VStack(alignment: .leading, spacing: 24) {
                            ForEach(providerKeys, id: \.self) { key in
                                VStack(alignment: .leading, spacing: 16) {
                                    if grouped, let name = visibleSeries.first(where: { $0.provider == key })?.providerName {
                                        Eyebrow(text: name, color: .white)
                                    }
                                    ForEach(visibleSeries.filter { $0.provider == key }) { series in
                                        UsageHistoryChart(series: series, domain: history.xDomain(now: timeline.date),
                                                          now: timeline.date, surface: Palette.provider(series.providerName))
                                    }
                                }
                                .padding(grouped ? 20 : 0)
                                .background(grouped ? Palette.provider(visibleSeries.first(where: { $0.provider == key })?.providerName ?? "") : .clear)
                            }
                        }
                    }
                }
            } else if !store.historyLoading.contains(range) {
                Text("History unavailable").font(.system(size: 16, weight: .semibold))
                Text(historyEmptyText).font(.system(size: 13)).lineSpacing(4)
            }
        }
        .task(id: range) {
            store.showHistory(visibilityID, range: range)
            await store.refreshHistory(range: range)
        }
        .onDisappear { store.hideHistory(visibilityID) }
    }
}

struct UsageHistoryScreen: View {
    @ObservedObject var store: UsageStore
    @Environment(\.dismiss) private var dismiss
    @State private var range: UsageHistoryRange = .week
    @State private var provider = "all"

    private var providers: [(key: String, name: String)] {
        let order = ["claude", "codex", "gemini", "zai", "muse", "alicloud", "commandcode"]
        var names: [String: String] = [:]
        for reading in store.snapshot?.providers ?? [] { names[MacConnection.routeKey(for: reading.provider)] = reading.provider }
        for history in store.history.values {
            for series in history.series { names[series.provider] = series.providerName }
        }
        return order.compactMap { key in names[key].map { (key, $0) } }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    HistoryRangePicker(selection: $range, color: Palette.ink)
                    Picker("Provider", selection: $provider) {
                        Text("All providers").tag("all")
                        ForEach(providers, id: \.key) { item in Text(item.name).tag(item.key) }
                    }
                    .tint(Palette.ink)
                    HistoryContentView(store: store, range: range, provider: provider == "all" ? nil : provider, grouped: true)
                }
                .padding(20)
                .frame(maxWidth: 700)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .foregroundStyle(Palette.ink)
            .background(Palette.paper.ignoresSafeArea())
            .navigationTitle("History")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .topBarTrailing) { Button("Done") { dismiss() } } }
            .refreshable { await store.refreshHistory(range: range) }
        }
        .presentationDragIndicator(.visible)
    }
}
