import Foundation
import Combine
#if canImport(AgoraRtcKit)
import AgoraRtcKit
#endif

class VideoSessionViewModel: NSObject, ObservableObject {
    @Published var isJoined: Bool = false
    @Published var isMuted: Bool = false
    @Published var isCameraOn: Bool = true
    @Published var sessionTimeRemaining: Int = 30 * 60 // Default 30 minutes
    
    @Published var localUid: UInt = 0
    @Published var remoteUid: UInt = 0
    
    private var timer: Timer?
    
    #if canImport(AgoraRtcKit)
    var agoraEngine: AgoraRtcEngineKit?
    #endif
    
    func joinChannel(channelName: String = "therapy_session_demo") {
        #if canImport(AgoraRtcKit)
        let config = AgoraRtcEngineConfig()
        config.appId = "YOUR_AGORA_APP_ID" // Replace with actual App ID when deployed
        agoraEngine = AgoraRtcEngineKit.sharedEngine(with: config, delegate: self)
        agoraEngine?.enableVideo()
        
        let options = AgoraRtcChannelMediaOptions()
        options.clientRoleType = .broadcaster
        options.channelProfile = .communication
        
        agoraEngine?.joinChannel(byToken: nil, channelId: channelName, uid: 0, mediaOptions: options)
        #endif
        
        isJoined = true
        startSessionTimer()
    }
    
    func leaveChannel() {
        #if canImport(AgoraRtcKit)
        agoraEngine?.leaveChannel(nil)
        AgoraRtcEngineKit.destroy()
        agoraEngine = nil
        #endif
        
        isJoined = false
        timer?.invalidate()
    }
    
    func toggleMute() {
        isMuted.toggle()
        #if canImport(AgoraRtcKit)
        agoraEngine?.muteLocalAudioStream(isMuted)
        #endif
    }
    
    func toggleCamera() {
        isCameraOn.toggle()
        #if canImport(AgoraRtcKit)
        agoraEngine?.muteLocalVideoStream(!isCameraOn)
        #endif
    }
    
    func startSessionTimer() {
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            if self.sessionTimeRemaining > 0 {
                self.sessionTimeRemaining -= 1
            } else {
                self.timer?.invalidate()
            }
        }
    }
}

#if canImport(AgoraRtcKit)
extension VideoSessionViewModel: AgoraRtcEngineDelegate {
    func rtcEngine(_ engine: AgoraRtcEngineKit, didJoinedOfUid uid: UInt, elapsed: Int) {
        DispatchQueue.main.async {
            self.remoteUid = uid
        }
    }
    
    func rtcEngine(_ engine: AgoraRtcEngineKit, didOfflineOfUid uid: UInt, reason: AgoraUserOfflineReason) {
        DispatchQueue.main.async {
            if self.remoteUid == uid {
                self.remoteUid = 0
            }
        }
    }
}
#endif
