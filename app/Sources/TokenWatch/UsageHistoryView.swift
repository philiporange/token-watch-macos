import SwiftUI
import Charts

struct UsageHistoryView: View {
    @ObservedObject var store: UsageStore
    @AppStorage("appLanguage") private var language = AppLanguage.english.rawValue
    @State private var range: UsageHistoryRange = .week
    @State private var provider: String = ""
    @State private var response: UsageHistoryResponse?
    @State private var availableProviders: [ProviderKind] = []

    private var loc: Loc { Loc(lang: AppLanguage(rawValue: language) ?? .english) }
    private var reloadID: String { "\(range.rawValue)/\(provider)/\(store.historyRevision)" }

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 20) {
                Picker(loc.historyRange, selection: $range) {
                    ForEach(UsageHistoryRange.allCases, id: \.self) { range in
                        Text(loc.historyRangeLabel(range)).tag(range)
                    }
                }
                .pickerStyle(.segmented)
                Picker(loc.historyProvider, selection: $provider) {
                    Text(loc.historyAll).tag("")
                    ForEach(availableProviders, id: \.self) { provider in
                        Text(provider.rawValue).tag(provider.routeKey)
                    }
                }
                .frame(width: 200)
            }
            .padding()
            Divider()
            if store.historyError != nil {
                Text(loc.historyUnavailable).foregroundStyle(.secondary).padding()
            }
            if let response {
                if response.series.isEmpty {
                    ContentUnavailableView {
                        Label(loc.usageHistory, systemImage: "chart.xyaxis.line")
                    } description: {
                        Text(loc.historyEmpty)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    ScrollView {
                        LazyVStack(spacing: 16) {
                            ForEach(response.series) { series in
                                UsageHistoryCard(series: series, response: response, loc: loc)
                            }
                        }
                        .padding()
                    }
                }
            } else {
                ProgressView().frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .frame(minWidth: 720, minHeight: 520)
        .task(id: reloadID) {
            // A full refresh bumps the revision once per provider; reload once the burst settles.
            if response != nil {
                do { try await Task.sleep(for: .milliseconds(400)) } catch { return }
            }
            availableProviders = await store.historyProviders()
            guard !Task.isCancelled else { return }
            let result = await store.history(range: range, provider: ProviderKind.from(routeKey: provider))
            guard !Task.isCancelled else { return }
            response = result
        }
    }
}

/// Display rules for the history charts, kept in step with the iPhone app and the web dashboard.
enum UsageHistoryChart {
    static func points(_ series: UsageHistorySeries) -> [UsageHistoryPoint] {
        if let last = series.points.last, series.current.t <= last.t { return series.points }
        return series.points + [series.current]
    }

    /// Splits readings into runs belonging to one quota window. Usage only falls when a
    /// window restarts, and a reading taken after the previous one's reset is a new window.
    /// Idle windows at zero join up, since nothing was used between them.
    static func segments(_ points: [UsageHistoryPoint], kind: String) -> [[UsageHistoryPoint]] {
        let duration = UsageHistory.durations(kind: kind).window * 3600
        var result: [[UsageHistoryPoint]] = []
        for point in points {
            if let last = result.last?.last {
                let idle = last.used == 0 && point.used == 0
                let reset = last.resetsAt.flatMap { $0 > last.t && !idle ? $0 : nil }
                let end = reset ?? last.t.addingTimeInterval(duration)
                if last.used - point.used < 1, point.t < end {
                    result[result.count - 1].append(point)
                    continue
                }
            }
            result.append([point])
        }
        return result
    }

    /// Drops readings inside a flat run; the drawn line is unchanged.
    static func simplified(_ segment: [UsageHistoryPoint]) -> [UsageHistoryPoint] {
        segment.enumerated().filter { index, point in
            index == 0 || index == segment.count - 1
                || segment[index - 1].used != point.used || segment[index + 1].used != point.used
        }.map(\.element)
    }

    /// Every chart shares one time axis. It starts at the first reading in range and extends
    /// to the latest reset, by at most a quarter of the history shown.
    static func domain(_ response: UsageHistoryResponse) -> ClosedRange<Date> {
        let now = response.generatedAt
        let first = min(now, response.series.compactMap { points($0).first?.t }.min() ?? now)
        let start = min(max(first, response.since ?? first), now.addingTimeInterval(-3600))
        let span = now.timeIntervalSince(start)
        let ahead = response.series.compactMap(\.current.resetsAt).map { $0.timeIntervalSince(now) }.max() ?? 0
        return start...now.addingTimeInterval(min(span * 0.25, max(0, ahead) + span * 0.02))
    }

    static func clipped(_ projection: UsageHistoryProjection, end: Date) -> UsageHistoryCoordinate {
        guard projection.to.t > end, projection.to.t > projection.from.t else { return projection.to }
        let fraction = max(0, end.timeIntervalSince(projection.from.t) / projection.to.t.timeIntervalSince(projection.from.t))
        return .init(t: end, used: projection.from.used + fraction * (projection.to.used - projection.from.used))
    }
}

struct UsageHistoryCard: View {
    let series: UsageHistorySeries
    let response: UsageHistoryResponse
    let loc: Loc
    @Environment(\.colorScheme) private var colorScheme

    private var accent: Color {
        AppTheme.chartAccent(for: ProviderKind.from(routeKey: series.provider) ?? .claude, dark: colorScheme == .dark)
    }
    /// The system's regional formats, unless the app is set to another language.
    private var locale: Locale {
        let language = loc.lang.rawValue
        return Locale.current.identifier.hasPrefix(language.prefix(2)) ? .current : Locale(identifier: language)
    }
    private func number(_ value: Double) -> String { value.formatted(.number.precision(.fractionLength(0...1)).locale(locale)) }
    private func date(_ value: Date) -> String { value.formatted(.dateTime.weekday(.abbreviated).day().month(.abbreviated).hour().minute().locale(locale)) }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 3) {
                    HStack(spacing: 7) {
                        Circle().fill(accent).frame(width: 9, height: 9)
                        Text(series.providerName + " · " + loc.historyLabel(series)).font(.headline)
                    }
                    Text(series.current.resetsAt.map { loc.historyReset + " " + date($0) } ?? loc.historyNoReset)
                        .font(.caption).foregroundStyle(.secondary)
                }
                Spacer()
                Text(number(series.current.used) + "%").font(.system(size: 26, weight: .semibold))
            }
            UsageHistoryPlot(series: series, domain: UsageHistoryChart.domain(response), now: response.generatedAt,
                             accent: accent, locale: locale, loc: loc)
                .frame(height: 210)
            projections
        }
        .padding(18)
        .background(RoundedRectangle(cornerRadius: 12).fill(Color.primary.opacity(0.035)))
        .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(Color.primary.opacity(0.08)))
    }

    @ViewBuilder private var projections: some View {
        if series.projections.isEmpty {
            if series.current.resetsAt != nil {
                Text(loc.historyNotEnough).font(.caption).foregroundStyle(.secondary)
            }
        } else {
            Grid(alignment: .leading, horizontalSpacing: 10, verticalSpacing: 6) {
                ForEach(series.projections, id: \.method) { projection in
                    let style = ProjectionStyle(projection, accent: accent)
                    GridRow {
                        Path { p in p.move(to: .init(x: 1, y: 4)); p.addLine(to: .init(x: 25, y: 4)) }
                            .stroke(style.color, style: style.stroke).frame(width: 26, height: 8)
                        Text(projection.method == "average" ? loc.historyAverage : loc.historyTrend(kind: series.kind))
                        Text(loc.historyProjection(rate: number(projection.ratePerHour), value: number(projection.atReset),
                            date: date(projection.limitAt ?? series.current.resetsAt ?? projection.to.t),
                            reachesLimit: projection.limitAt != nil))
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .font(.caption)
        }
    }
}

private struct ProjectionStyle {
    let color: Color
    let stroke: StrokeStyle

    init(_ projection: UsageHistoryProjection, accent: Color) {
        let average = projection.method == "average"
        color = average ? accent : Color.primary.opacity(0.55)
        stroke = StrokeStyle(lineWidth: 2, lineCap: .round, dash: average ? [6, 5] : [0.5, 5])
    }
}

private struct UsageHistoryPlot: View {
    let series: UsageHistorySeries
    let domain: ClosedRange<Date>
    let now: Date
    let accent: Color
    let locale: Locale
    let loc: Loc

    private var points: [UsageHistoryPoint] { UsageHistoryChart.points(series) }
    private var span: TimeInterval { domain.upperBound.timeIntervalSince(domain.lowerBound) }

    var body: some View {
        let points = points
        let segments = UsageHistoryChart.segments(points, kind: series.kind).map(UsageHistoryChart.simplified)
        let lineWidth = segments.count > 60 ? 1.25 : 2.0
        // Headroom keeps a line at the limit whole and gives the reset label a place.
        let top = max(100, points.map(\.used).max() ?? 100) * 1.09
        Chart {
            RectangleMark(xStart: .value(loc.historyTime, now), xEnd: .value(loc.historyTime, domain.upperBound))
                .foregroundStyle(Color.primary.opacity(0.03))
            RuleMark(y: .value(loc.historyLimit, 100))
                .foregroundStyle(Color.primary.opacity(0.45))
                .lineStyle(StrokeStyle(lineWidth: 1, dash: [6, 4]))
            if let reset = series.current.resetsAt, reset > now, domain.contains(reset) {
                RuleMark(x: .value(loc.historyReset, reset))
                    .foregroundStyle(Color.primary.opacity(0.3))
                    .lineStyle(StrokeStyle(lineWidth: 1))
            }
            ForEach(Array(segments.enumerated()), id: \.offset) { index, segment in
                if segment.count == 1 {
                    PointMark(x: .value(loc.historyTime, segment[0].t), y: .value(loc.historyValue, segment[0].used))
                        .foregroundStyle(accent).symbolSize(9)
                } else {
                    ForEach(segment, id: \.t) { point in
                        AreaMark(x: .value(loc.historyTime, point.t), y: .value(loc.historyValue, point.used),
                                 series: .value(loc.usage, "window \(index)"), stacking: .unstacked)
                            .foregroundStyle(LinearGradient(colors: [accent.opacity(0.28), accent.opacity(0.04)],
                                                            startPoint: .top, endPoint: .bottom))
                            .alignsMarkStylesWithPlotArea()
                        LineMark(x: .value(loc.historyTime, point.t), y: .value(loc.historyValue, point.used),
                                 series: .value(loc.usage, "window \(index)"))
                            .foregroundStyle(accent)
                            .lineStyle(StrokeStyle(lineWidth: lineWidth, lineCap: .round, lineJoin: .round))
                    }
                }
            }
            ForEach(series.projections, id: \.method) { projection in
                let style = ProjectionStyle(projection, accent: accent)
                let end = UsageHistoryChart.clipped(projection, end: domain.upperBound)
                ForEach([projection.from, end], id: \.t) { point in
                    LineMark(x: .value(loc.historyTime, point.t), y: .value(loc.historyValue, point.used),
                             series: .value(loc.usage, projection.method))
                        .foregroundStyle(style.color).lineStyle(style.stroke)
                }
            }
            PointMark(x: .value(loc.historyTime, series.current.t), y: .value(loc.historyValue, series.current.used))
                .symbol { UsageHistoryMarker(color: accent) }
        }
        .chartXScale(domain: domain)
        .chartYScale(domain: 0...top)
        .chartXAxis {
            AxisMarks(values: .automatic(desiredCount: 6)) { _ in
                AxisTick(length: 4, stroke: StrokeStyle(lineWidth: 1)).foregroundStyle(Color.primary.opacity(0.2))
                AxisValueLabel(format: axisFormat, collisionResolution: .greedy)
            }
        }
        .chartYAxis {
            AxisMarks(values: [0, 25, 50, 75, 100]) { value in
                AxisGridLine(stroke: StrokeStyle(lineWidth: 1)).foregroundStyle(Color.primary.opacity(value.index == 4 ? 0 : 0.08))
                AxisValueLabel { if let percent = value.as(Int.self), percent % 50 == 0 { Text("\(percent)%").monospacedDigit() } }
            }
        }
        .chartOverlay { proxy in
            GeometryReader { geometry in
                if let frame = proxy.plotFrame {
                    let plot = geometry[frame]
                    resetLabel(proxy, plot: plot)
                    UsageHistoryHover(points: points, proxy: proxy, plot: plot, accent: accent, locale: locale)
                }
            }
        }
    }

    private var axisFormat: Date.FormatStyle {
        let style = Date.FormatStyle(locale: locale)
        return switch span / 86400 {
        case ..<2: style.hour().minute()
        case ..<12: style.weekday(.abbreviated).day()
        case ..<200: style.day().month(.abbreviated)
        default: style.month(.abbreviated).year()
        }
    }

    /// Names the reset line on whichever side has room.
    @ViewBuilder private func resetLabel(_ proxy: ChartProxy, plot: CGRect) -> some View {
        if let reset = series.current.resetsAt, reset > now, domain.contains(reset), let x = proxy.position(forX: reset) {
            let trailing = x > plot.width / 2
            Text(loc.historyReset).font(.caption2).foregroundStyle(.secondary)
                .fixedSize()
                .frame(width: max(0, trailing ? x - 5 : plot.width - x - 5), alignment: trailing ? .trailing : .leading)
                .offset(x: plot.minX + (trailing ? 0 : x + 5), y: plot.minY)
        }
    }
}

private struct UsageHistoryMarker: View {
    let color: Color
    var body: some View {
        Circle().fill(color).frame(width: 8, height: 8)
            .padding(2).background(Circle().fill(Color(nsColor: .windowBackgroundColor)))
    }
}

/// Owns the hover state so tracking the pointer never redraws the chart beneath.
private struct UsageHistoryHover: View {
    let points: [UsageHistoryPoint]
    let proxy: ChartProxy
    let plot: CGRect
    let accent: Color
    let locale: Locale
    @State private var hover: UsageHistoryPoint?

    var body: some View {
        ZStack(alignment: .topLeading) {
            Rectangle().fill(.clear).contentShape(Rectangle())
                .onContinuousHover { phase in
                    guard case .active(let location) = phase, plot.contains(location),
                          let time: Date = proxy.value(atX: location.x - plot.minX) else { hover = nil; return }
                    hover = points.min { abs($0.t.timeIntervalSince(time)) < abs($1.t.timeIntervalSince(time)) }
                }
            if let hover, let x = proxy.position(forX: hover.t), let y = proxy.position(forY: hover.used) {
                UsageHistoryTooltip(point: hover, x: x, y: y, plot: plot, accent: accent, locale: locale)
                    .allowsHitTesting(false)
            }
        }
    }
}

struct UsageHistoryTooltip: View {
    let point: UsageHistoryPoint
    let x: CGFloat
    let y: CGFloat
    let plot: CGRect
    let accent: Color
    let locale: Locale

    var body: some View {
        let trailing = x > plot.width / 2
        ZStack(alignment: .topLeading) {
            Rectangle().fill(Color.primary.opacity(0.35)).frame(width: 1, height: plot.height)
                .offset(x: plot.minX + x - 0.5, y: plot.minY)
            UsageHistoryMarker(color: accent).offset(x: plot.minX + x - 6, y: plot.minY + y - 6)
            VStack(alignment: .leading, spacing: 1) {
                Text(point.used.formatted(.number.precision(.fractionLength(0...1)).locale(locale)) + "%")
                    .font(.callout.weight(.semibold))
                Text(point.t.formatted(.dateTime.weekday(.abbreviated).day().month(.abbreviated).hour().minute().locale(locale)))
                    .font(.caption).foregroundStyle(.secondary)
            }
            .padding(.horizontal, 9).padding(.vertical, 6)
            .background(RoundedRectangle(cornerRadius: 7).fill(Color(nsColor: .windowBackgroundColor))
                .shadow(color: .black.opacity(0.18), radius: 5, y: 2))
            .overlay(RoundedRectangle(cornerRadius: 7).strokeBorder(Color.primary.opacity(0.1)))
            .fixedSize()
            .frame(width: max(0, trailing ? x - 12 : plot.width - x - 12), alignment: trailing ? .trailing : .leading)
            .offset(x: plot.minX + (trailing ? 0 : x + 12), y: plot.minY)
        }
    }
}
