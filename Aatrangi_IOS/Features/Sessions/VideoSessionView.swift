import SwiftUI

struct VideoSessionView: View {
    let session: Session
    @StateObject private var viewModel = VideoSessionViewModel()
    @Environment(\.presentationMode) var presentationMode
    
    var timeFormatted: String {
        let minutes = viewModel.sessionTimeRemaining / 60
        let seconds = viewModel.sessionTimeRemaining % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
    
    var body: some View {
        ZStack {
            Color.black.edgesIgnoringSafeArea(.all)
            
            // Remote Video Configuration Setup
            #if canImport(AgoraRtcKit)
            if viewModel.remoteUid != 0 {
                VideoViewContainer(uid: viewModel.remoteUid, agoraEngine: viewModel.agoraEngine, isLocal: false)
                    .edgesIgnoringSafeArea(.all)
            } else {
                VStack {
                    Spacer()
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                        .scaleEffect(1.5)
                        .padding()
                    Text("Waiting for \(session.therapistName)...")
                        .foregroundColor(.white)
                        .font(.headline)
                    Spacer()
                }
            }
            #else
            VStack {
                Spacer()
                ProgressView()
                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                    .scaleEffect(1.5)
                    .padding()
                Text("Waiting for \(session.therapistName) (Mock View)...")
                    .foregroundColor(.white)
                    .font(.headline)
                Spacer()
            }
            #endif
            
            // Local Video Overlay bounds setup
            VStack {
                HStack {
                    Spacer()
                    if viewModel.isCameraOn {
                        #if canImport(AgoraRtcKit)
                        VideoViewContainer(uid: viewModel.localUid, agoraEngine: viewModel.agoraEngine, isLocal: true)
                            .frame(width: 120, height: 160)
                            .cornerRadius(12)
                            .shadow(radius: 5)
                            .padding()
                        #else
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color.gray)
                            .frame(width: 120, height: 160)
                            .overlay(Text("Local Feed").foregroundColor(.white))
                            .shadow(radius: 5)
                            .padding()
                        #endif
                    } else {
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color.gray)
                            .frame(width: 120, height: 160)
                            .overlay(Image(systemName: "video.slash.fill").foregroundColor(.white))
                            .padding()
                    }
                }
                Spacer()
            }
            
            // Control Hub and Top Header
            VStack {
                // Top Overlay Context Layer
                HStack {
                    VStack(alignment: .leading) {
                        Text(session.therapistName)
                            .font(.headline)
                            .foregroundColor(.white)
                        
                        Text("Session Time Remaining: \(timeFormatted)")
                            .font(.subheadline)
                            .foregroundColor(.white.opacity(0.8))
                    }
                    Spacer()
                }
                .padding()
                .background(Color.black.opacity(0.4))
                
                Spacer()
                
                // Controls Action Flow
                VideoControlBar(
                    isMuted: viewModel.isMuted,
                    isCameraOn: viewModel.isCameraOn,
                    onMuteToggle: { viewModel.toggleMute() },
                    onCameraToggle: { viewModel.toggleCamera() },
                    onEndSession: {
                        viewModel.leaveChannel()
                        presentationMode.wrappedValue.dismiss()
                    }
                )
                .padding(.bottom, 30)
            }
        }
        .navigationBarHidden(true)
        .onAppear {
            let mockChannel = session.channelName ?? "therapy_session_demo"
            viewModel.joinChannel(channelName: mockChannel)
        }
    }
}
