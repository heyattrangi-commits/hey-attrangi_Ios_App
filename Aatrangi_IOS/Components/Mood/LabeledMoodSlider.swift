import SwiftUI

/// Web parity: label + hint + value + 1…10 slider (`SliderRow` in `MoodTrackerClient.tsx`).
struct LabeledMoodSlider: View {
    let label: String
    let hint: String
    @Binding var value: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(label)
                    .font(.subheadline)
                    .fontWeight(.medium)
                Spacer()
                Text("\(value)")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(.orange)
                    .monospacedDigit()
            }
            Text(hint)
                .font(.caption)
                .foregroundColor(.secondary)
            Slider(value: Binding(
                get: { Double(value) },
                set: { value = Int($0.rounded()) }
            ), in: 1...10, step: 1)
            .tint(.orange)
        }
    }
}
