//
//  CallViewModel.swift
//  ChatApp_Socket
//
//  Created by Sumit Raj Chingari on 11/02/26.
//

import Foundation
import WebRTC
import Combine

final class CallViewModel: ObservableObject {
    
    @Published var isMuted: Bool = false
    @Published var isSpeakerOn: Bool = true
    @Published var isVideoEnabled: Bool = true
    
    @Published var audioCallState: AudioCallState = .idle
    @Published var videoCallState: VideoCallState = .idle
    
    
    @Published var localVideoTrack: RTCVideoTrack?
    @Published var remoteVideoTrack: RTCVideoTrack?

    
    enum AudioCallState {
        case idle
        case calling
        case ringing
        case connected
        case ended
    }
    
    enum VideoCallState {
        case idle
        case calling
        case ringing
        case connected
        case ended
    }

    // MARK: - Private

    private let webRTCClient = WebRTCClient()
    private let signaling = SignalingService.shared

    private let roomId: String

    // MARK: - Init

    init(roomId: String) {
        self.roomId = roomId
        webRTCClient.delegate = self
        setupSignaling()
    }
    
    private func setupSignaling() {

           signaling.onOffer { [weak self] offerDict in
               guard let self = self else { return }

               self.audioCallState = .ringing
               self.videoCallState = .ringing

               let sdp = RTCSessionDescription(
                   type: .offer,
                   sdp: offerDict["sdp"] as? String ?? ""
               )
               
               self.webRTCClient.startLocalAudio()
               self.webRTCClient.startLocalVideo()
               self.localVideoTrack = self.webRTCClient.getLocalVideoTrack()

               self.webRTCClient.setRemoteDescription(sdp)
               

               self.webRTCClient.createAnswer { answer in
                   self.signaling.sendAnswer(
                       roomId: self.roomId,
                       answer: [
                           "sdp": answer.sdp,
                           "type": answer.type.rawValue
                       ]
                   )
               }
           }

           signaling.onAnswer { [weak self] answerDict in
               guard let self = self else { return }

               let sdp = RTCSessionDescription(
                   type: .answer,
                   sdp: answerDict["sdp"] as? String ?? ""
               )

               self.webRTCClient.setRemoteDescription(sdp)
               self.audioCallState = .connected
               self.videoCallState = .connected
               
           }

           signaling.onIceCandidate { [weak self] candidateDict in
               guard let self = self else { return }
               
               let index = candidateDict["sdpMLineIndex"] as? Int ?? 0
               
               let candidate = RTCIceCandidate(
                   sdp: candidateDict["sdp"] as? String ?? "",
                   sdpMLineIndex: Int32(index),
                   sdpMid: candidateDict["sdpMid"] as? String
               )

               self.webRTCClient.addIceCandidate(candidate)
           }
        
        signaling.onEndCall { [weak self] in
            guard let self = self else { return }

            DispatchQueue.main.async {
                self.webRTCClient.endCall()
                self.localVideoTrack = nil
                self.remoteVideoTrack = nil
                self.audioCallState = .idle
                self.videoCallState = .idle
            }
        }

        
        
       }
}

extension CallViewModel {

    func startAudioCall() {

        audioCallState = .calling

        webRTCClient.startLocalAudio()

        webRTCClient.createOffer { [weak self] offer in
            guard let self = self else { return }

            self.signaling.sendOffer(
                roomId: self.roomId,
                offer: [
                    "sdp": offer.sdp,
                    "type": offer.type.rawValue
                ]
            )
        }
    }

    func startVideoCall() {


        videoCallState = .calling

        webRTCClient.startLocalAudio()

        webRTCClient.startLocalVideo()

        localVideoTrack = webRTCClient.getLocalVideoTrack()

        webRTCClient.createOffer { [weak self] offer in
            guard let self = self else { return }

            self.signaling.sendOffer(
                roomId: self.roomId,
                offer: [
                    "sdp": offer.sdp,
                    "type": offer.type.rawValue
                ]
            )
        }
    }

}

extension CallViewModel {

    func toggleMute() {
        isMuted.toggle()
        webRTCClient.setMute(isMuted)
    }

    func toggleSpeaker() {
        isSpeakerOn.toggle()
        webRTCClient.setSpeaker(enabled: isSpeakerOn)
    }

    func toggleCamera() {
        isVideoEnabled.toggle()
        webRTCClient.setVideoEnabled(isVideoEnabled)
    }

    func endCall(isVideo : Bool) {
        
        signaling.sendEndCall(roomId: roomId)
        webRTCClient.endCall()
        
        if isVideo {
            videoCallState = .idle
            localVideoTrack = nil
            remoteVideoTrack = nil
        }
        
        audioCallState = .idle
    }

}

extension CallViewModel: WebRTCClientDelegate {

    func webRTCClient(_ client: WebRTCClient,
                      didDiscoverLocalCandidate candidate: RTCIceCandidate) {

        signaling.sendIceCandidate(
            roomId: roomId,
            candidate: [
                "sdp": candidate.sdp,
                "sdpMid": candidate.sdpMid ?? "",
                "sdpMLineIndex": candidate.sdpMLineIndex
            ]
        )
    }

    func webRTCClient(_ client: WebRTCClient,
                      didReceiveRemoteVideoTrack track: RTCVideoTrack) {
        print("We get the remote video track!")
        DispatchQueue.main.async {
            self.remoteVideoTrack = track
        }
    }


    func webRTCClient(_ client: WebRTCClient,
                      didChangeConnectionState state: RTCIceConnectionState) {

        if state == .connected  {
            DispatchQueue.main.async {
                self.audioCallState = .connected
                self.videoCallState = .connected
            }
        }
        
        if state == .disconnected  {
            DispatchQueue.main.async {
                self.audioCallState = .idle
                self.videoCallState = .idle
            }
        }
    }
}




