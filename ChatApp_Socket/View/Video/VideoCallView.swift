//
//  VideoCallView.swift
//  ChatApp_Socket
//
//  Created by Sumit Raj Chingari on 11/02/26.
//

import SwiftUI
import WebRTC

struct VideoCallView: View {

    @ObservedObject var viewModel: CallViewModel

    var body: some View {

        ZStack {

            // Remote Video (Full Screen)
//            if let remoteVideoTrack = viewModel.remoteVideoTrack {
//                VideoView(track: remoteVideoTrack)
//                    .ignoresSafeArea()
//            } else {
//                EmptyView()
//            }
            
            VideoView(track: viewModel.remoteVideoTrack)
                .ignoresSafeArea()

            VStack {

                HStack {
                    Spacer()

                    // Local Preview (Top Right)
                    VideoView(track: viewModel.localVideoTrack)
                        .frame(width: 120, height: 180)
                        .cornerRadius(12)
                        .padding()
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(style: StrokeStyle(lineWidth: 1))
                        )
                }
                .padding()

                Spacer()

                if viewModel.videoCallState == .idle {

                    HStack(spacing:20){
                        Button {
                            viewModel.startVideoCall()
                        } label: {
                            Text("Start Video Call")
                                .padding()
                                .font(.system(size: 24,weight: .bold))
                                .background(Color.green)
                                .foregroundColor(.white)
                                .cornerRadius(12)
                            
                            Image(systemName: "video")
                                .resizable()
                                .frame(width: 60, height: 40)
                                .foregroundStyle(.black)
                            
                        }
                    }
                    .frame(width: 300,height: 50)
                    .padding()
                    .background(Color.green)
                    .cornerRadius(30)
                

                } else {

                    HStack(spacing: 40) {

                        Button {
                            viewModel.toggleMute()
                        } label: {
                            Image(systemName: viewModel.isMuted ? "mic.slash.fill" : "mic.fill")
                                .font(.title)
                        }

                        Button {
                            viewModel.toggleCamera()
                        } label: {
                            Image(systemName: viewModel.isVideoEnabled ? "video.fill" : "video.slash.fill")
                                .font(.title)
                        }

                        Button {
                            viewModel.toggleSpeaker()
                        } label: {
                            Image(systemName: viewModel.isSpeakerOn ? "speaker.wave.3.fill" : "speaker.slash.fill")
                                .font(.title)
                        }

                        Button {
                            viewModel.endCall(isVideo: true)
                        } label: {
                            Image(systemName: "phone.down.fill")
                                .font(.title)
                                .foregroundColor(.red)
                        }
                    }
                    .padding(.bottom, 30)
                }
            }
        }
        .onDisappear{
            viewModel.endCall(isVideo: true)
        }
    }
}

#Preview {
    VideoCallView(viewModel: CallViewModel(roomId: "123"))
}
