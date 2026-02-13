//
//  AudioCallView.swift
//  ChatApp_Socket
//
//  Created by Sumit Raj Chingari on 11/02/26.
//

import SwiftUI

struct AudioCallView: View {

    @ObservedObject var viewModel: CallViewModel

    var body: some View {

        ZStack{
            
            LinearGradient(gradient: Gradient(colors: [Color.blue, Color.blue.opacity(0.8), Color.blue.opacity(0.3)]), startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea(edges: .all)
            
            
            VStack(spacing: 40) {
                
                Text("Audio Call 📞")
                    .font(.largeTitle)
                    .bold()
                    .foregroundStyle(.white.opacity(0.8))
                
                Spacer()
                
                if viewModel.audioCallState == .idle || viewModel.audioCallState == .ended {
                    
                    VStack(spacing:30){
                        Image(systemName: "person.circle")
                            .resizable()
                            .frame(width: 200,height: 200)
                            .foregroundStyle(.white.opacity(0.7))
                        
                        
                        Button {
                            viewModel.startAudioCall()
                        } label: {
                            Text("Start Audio Call")
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.green)
                                .foregroundColor(.black)
                                .fontWeight(.bold)
                                .cornerRadius(12)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 10)
                                        .stroke(style: StrokeStyle(lineWidth: 1))
                                )
                        }
                        .padding(.horizontal)
                    }
                    
                    
                    
                } else {
                    
                    VStack(spacing:50){
                        
                        Image(systemName: "person.circle")
                            .resizable()
                            .frame(width: 200,height: 200)
                            .foregroundStyle(.white.opacity(0.7))
                        
                        HStack(spacing: 50) {
                            
                            Button {
                                viewModel.toggleMute()
                            } label: {
                                Image(systemName: viewModel.isMuted ? "mic.slash.fill" : "mic.fill")
                                    .font(.title)
                                    .foregroundStyle(.white)
                                
                            }
                            
                            Button {
                                viewModel.toggleSpeaker()
                            } label: {
                                Image(systemName: viewModel.isSpeakerOn ? "speaker.wave.3.fill" : "speaker.slash.fill")
                                    .font(.title)
                                    .foregroundStyle(.white)
                            }
                            
                            Button {
                                viewModel.endCall(isVideo: false)
                            } label: {
                                Image(systemName: "phone.down.fill")
                                    .font(.title)
                                    .foregroundColor(.red)
                            }
                        }
                    }
                }
                
                Spacer()
            }
            .padding()
            .onDisappear {
                viewModel.endCall(isVideo: false)
            }
        }
    }
        
}


#Preview {
    AudioCallView(viewModel: CallViewModel(roomId: "123"))
}
