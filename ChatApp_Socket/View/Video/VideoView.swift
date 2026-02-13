//
//  VideoView.swift
//  ChatApp_Socket
//
//  Created by Sumit Raj Chingari on 11/02/26.
//

import SwiftUI
import WebRTC

struct VideoView: UIViewRepresentable {

    let track: RTCVideoTrack?

    func makeUIView(context: Context) -> RTCMTLVideoView {
        let view = RTCMTLVideoView()
        view.videoContentMode = .scaleAspectFill
        return view
    }

    func updateUIView(_ uiView: RTCMTLVideoView, context: Context) {
        if let track = track {
            print("Got Local Video Track from VideoView........")
            track.add(uiView)
        }
    }
}

