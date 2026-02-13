//
//  HomeView.swift
//  ChatApp_Socket
//
//  Created by Sumit Raj Chingari on 11/02/26.
//

import SwiftUI

struct HomeView: View {

    let roomId: String
    let name: String
    let id: String
    
    
    @StateObject private var callVM: CallViewModel
    

    init(roomId: String,name:String) {
        self.roomId = roomId
        self.name = name
        _callVM = StateObject(wrappedValue: CallViewModel(roomId: roomId))
        self.id = UUID().uuidString
    }

    var body: some View {
        TabView {

            ChatViews(roomId: roomId, name: name, id: id)
                .tabItem {
                    Label("Chat", systemImage: "message")
                }

            AudioCallView(viewModel: callVM)
                .tabItem {
                    Label("Audio", systemImage: "phone")
                }

            VideoCallView(viewModel: callVM)
                .tabItem {
                    Label("Video", systemImage: "video")
                }
        }
        .navigationTitle(name)
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
        .toolbar {
             ToolbarItem(placement: .navigationBarTrailing) {
                 Text("Room: \(roomId)")
                     .font(.caption)
             }
         }
    }
}


#Preview {
    HomeView(roomId: "123", name: "Sumit")
}
