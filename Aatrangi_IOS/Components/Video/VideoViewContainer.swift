import SwiftUI
#if canImport(AgoraRtcKit)
import AgoraRtcKit
#endif

struct VideoViewContainer: UIViewRepresentable {
    var uid: UInt
    weak var agoraEngine: AnyObject? // Generic pointer avoiding build errors without Agora SPM
    var isLocal: Bool
    
    func makeUIView(context: Context) -> UIView {
        let view = UIView()
        view.backgroundColor = .black
        
        #if canImport(AgoraRtcKit)
        guard let engine = agoraEngine as? AgoraRtcEngineKit else { return view }
        
        let videoCanvas = AgoraRtcVideoCanvas()
        videoCanvas.uid = uid
        videoCanvas.renderMode = .hidden
        videoCanvas.view = view
        
        if isLocal {
            engine.setupLocalVideo(videoCanvas)
            engine.startPreview()
        } else {
            engine.setupRemoteVideo(videoCanvas)
        }
        #endif
        
        return view
    }
    
    func updateUIView(_ uiView: UIView, context: Context) {
        #if canImport(AgoraRtcKit)
        guard let engine = agoraEngine as? AgoraRtcEngineKit else { return }
        
        let videoCanvas = AgoraRtcVideoCanvas()
        videoCanvas.uid = uid
        videoCanvas.renderMode = .hidden
        videoCanvas.view = uiView
        
        if isLocal {
            engine.setupLocalVideo(videoCanvas)
        } else {
            engine.setupRemoteVideo(videoCanvas)
        }
        #endif
    }
}
