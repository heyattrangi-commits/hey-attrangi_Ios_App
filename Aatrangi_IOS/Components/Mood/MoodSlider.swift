import SwiftUI

struct MoodSlider: View {
    @Binding var value: Int
    
    var moodColor: Color {
        switch value {
        case 1...3: return .red
        case 4...6: return .yellow
        case 7...10: return .green
        default: return .gray
        }
    }
    
    var moodEmoji: String {
        switch value {
        case 1...3: return "😢"
        case 4...6: return "😐"
        case 7...10: return "😊"
        default: return "😶"
        }
    }
    
    var body: some View {
        VStack(spacing: 16) {
            Text("\(moodEmoji) \(value)")
                .font(.system(size: 40, weight: .bold))
                .foregroundColor(moodColor)
            
            Slider(
                value: Binding(
                    get: { Double(self.value) },
                    set: { self.value = Int($0) }
                ),
                in: 1...10,
                step: 1
            )
            .accentColor(moodColor)
            
            HStack {
                Text("Low")
                    .font(.caption)
                    .foregroundColor(.secondary)
                Spacer()
                Text("High")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(16)
    }
}
