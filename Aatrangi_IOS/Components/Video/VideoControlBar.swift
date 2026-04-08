import SwiftUI

struct VideoControlBar: View {
    let isMuted: Bool
    let isCameraOn: Bool
    let onMuteToggle: () -> Void
    let onCameraToggle: () -> Void
    let onEndSession: () -> Void
    
    var body: some View {
        HStack(spacing: 30) {
            Button(action: onMuteToggle) {
                Image(systemName: isMuted ? "mic.slash.fill" : "mic.fill")
                    .font(.title2)
                    .foregroundColor(.white)
                    .padding(16)
                    .background(isMuted ? Color.red : Color.gray.opacity(0.8))
                    .clipShape(Circle())
            }
            
            Button(action: onEndSession) {
                Image(systemName: "phone.down.fill")
                    .font(.title2)
                    .foregroundColor(.white)
                    .padding(16)
                    .background(Color.red)
                    .clipShape(Circle())
            }
            .padding(.horizontal, 10)
            
            Button(action: onCameraToggle) {
                Image(systemName: isCameraOn ? "video.fill" : "video.slash.fill")
                    .font(.title2)
                    .foregroundColor(.white)
                    .padding(16)
                    .background(isCameraOn ? Color.gray.opacity(0.8) : Color.red)
                    .clipShape(Circle())
            }
        }
        .padding(.vertical, 16)
        .padding(.horizontal, 30)
        .background(Color.black.opacity(0.6))
        .cornerRadius(30)
    }
}
