import SwiftUI

struct ChatInputBar: View {
    @Binding var text: String
    var onSend: () -> Void
    var disabled: Bool = false
    
    var body: some View {
        HStack(spacing: 12) {
            TextField("Share what's on your mind…", text: $text)
                .padding(12)
                .background(Color.attrangiCard)
                .cornerRadius(20)
                .foregroundColor(.white)
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(Color.white.opacity(0.1), lineWidth: 1)
                )
            
            Button(action: onSend) {
                Image(systemName: "paperplane.fill")
                    .font(.system(size: 20))
                    .foregroundColor(.white)
                    .padding(10)
                    .background(text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || disabled ? Color.gray : Color.attrangiOrange)
                    .clipShape(Circle())
            }
            .disabled(text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || disabled)
        }
        .padding(.horizontal)
        .padding(.vertical, 8)
        .background(Color.attrangiBackground)
    }
}
