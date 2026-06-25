import WidgetKit
import SwiftUI
import StrandDesign

// MARK: - Shared helpers

private extension WidgetSnapshot {
    /// Green ≥67, yellow ≥34, red below.
    var recoveryColor: Color {
        guard let r = recovery else { return Color(white: 0.5) }
        return r >= 67 ? StrandPalette.statusPositive
             : r >= 34 ? StrandPalette.statusWarning
             :            StrandPalette.statusCritical
    }

    var recoveryText: String  { recovery.map   { "\($0)" }       ?? "--" }
    var rhrText: String       { restingHr.map  { "\($0)" }       ?? "--" }
    var hrvText: String       { hrv.map        { "\($0)" }       ?? "--" }
}

// MARK: - accessoryCircular  ─  recovery ring

/// Lock-screen circular widget: a full 360° progress ring tinted green/yellow/red by recovery
/// score, with the score number rendered in the centre. Uses the system `.accessoryCircular`
/// gauge style so it obeys the lock-screen rendering mode (Vibrant / Accented / Full Color)
/// automatically. Background is `.clear` — the OS owns the lock-screen backdrop.
struct NOOPCircularView: View {
    let snap: WidgetSnapshot
    @Environment(\.widgetRenderingMode) private var renderingMode

    var body: some View {
        Gauge(value: Double(snap.recovery ?? 0), in: 0...100) {
            EmptyView()
        } currentValueLabel: {
            Text(snap.recoveryText)
                .font(.system(size: 15, weight: .bold, design: .rounded))
                .minimumScaleFactor(0.7)
                // In .fullColor (StandBy) show the semantic recovery colour; on a standard
                // lock screen let the OS tint rule so the number stays legible on any wallpaper.
                .foregroundStyle(renderingMode == .fullColor ? snap.recoveryColor : .primary)
        }
        .gaugeStyle(.accessoryCircular)
        // Ring arc colour — honoured in .fullColor; system maps it to vibrant/accented tones otherwise.
        .tint(snap.recoveryColor)
    }
}

struct NOOPCircularWidget: Widget {
    let kind = "NOOPCircularWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: NOOPProvider()) { entry in
            NOOPCircularView(snap: entry.snapshot)
                .containerBackground(.clear, for: .widget)
        }
        .configurationDisplayName("Recovery Ring")
        .description("Recovery score as a colour-coded ring — green, yellow, or red.")
        .supportedFamilies([.accessoryCircular])
    }
}

// MARK: - accessoryRectangular  ─  recovery · RHR · HRV

/// Lock-screen rectangular widget.
///
/// Layout (fits the ~170 × 52pt accessoryRectangular slot):
///
///   ↺ 72%          ♡ 52 bpm
///   〜 HRV  64 ms
///
/// Recovery and resting HR sit side-by-side on the top row so both headline numbers are
/// immediately readable. HRV on the second row provides context without competing for space.
struct NOOPRectangularView: View {
    let snap: WidgetSnapshot
    @Environment(\.widgetRenderingMode) private var renderingMode

    private var recoveryColor: Color {
        renderingMode == .fullColor ? snap.recoveryColor : .primary
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            // Row 1 — recovery (left) + RHR (right)
            HStack(alignment: .firstTextBaseline) {
                statPill(icon: "arrow.trianglehead.2.clockwise",
                         value: snap.recoveryText,
                         unit: "%",
                         tint: recoveryColor)
                Spacer(minLength: 8)
                statPill(icon: "heart.fill",
                         value: snap.rhrText,
                         unit: "bpm",
                         tint: renderingMode == .fullColor ? StrandPalette.statusCritical : .primary)
            }

            // Row 2 — HRV
            HStack(spacing: 3) {
                Image(systemName: "waveform.path.ecg")
                    .font(.system(size: 10, weight: .medium))
                    .foregroundStyle(.secondary)
                Text("HRV")
                    .font(.system(size: 10, weight: .medium))
                    .foregroundStyle(.secondary)
                Text(snap.hrvText)
                    .font(.system(size: 11, weight: .semibold, design: .rounded))
                    .foregroundStyle(.primary)
                Text("ms")
                    .font(.system(size: 10, weight: .regular))
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
    }

    /// One inline label+value combination: an SF Symbol icon, the numeric value in rounded bold,
    /// and a small unit suffix. Used for both the recovery and RHR cells in row 1.
    private func statPill(icon: String, value: String, unit: String, tint: Color) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 3) {
            Image(systemName: icon)
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(tint)
            Text(value)
                .font(.system(size: 16, weight: .bold, design: .rounded))
                .foregroundStyle(tint)
            Text(unit)
                .font(.system(size: 10, weight: .regular))
                .foregroundStyle(.secondary)
        }
    }
}

struct NOOPRectangularWidget: Widget {
    let kind = "NOOPRectangularWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: NOOPProvider()) { entry in
            NOOPRectangularView(snap: entry.snapshot)
                .containerBackground(.clear, for: .widget)
        }
        .configurationDisplayName("Recovery + HRV")
        .description("Recovery %, resting heart rate, and HRV on your lock screen.")
        .supportedFamilies([.accessoryRectangular])
    }
}
