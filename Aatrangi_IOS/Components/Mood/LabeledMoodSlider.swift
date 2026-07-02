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
                    .foregroundColor(.white)
                Spacer()
                Text("\(value)")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(.attrangiOrange)
                    .monospacedDigit()
            }
            Text(hint)
                .font(.caption)
                .foregroundColor(.gray)
            
            ZStack {
                // Gradient Track
                LinearGradient(
                    colors: [.attrangiYellow, .attrangiCoral, .attrangiOrange, .attrangiRed],
                    startPoint: .leading,
                    endPoint: .trailing
                )
                .frame(height: 4)
                .cornerRadius(2)
                .opacity(0.3)
                
                Slider(value: Binding(
                    get: { Double(value) },
                    set: { value = Int($0.rounded()) }
                ), in: 1...10, step: 1)
                .tint(.attrangiOrange)
            }
            .padding(.top, 4)
        }
    }
}
