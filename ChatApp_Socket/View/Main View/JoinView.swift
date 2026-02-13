//
//  JoinView.swift
//  ChatApp_Socket
//
//  Created by Sumit Raj Chingari on 10/02/26.
//

import SwiftUI

struct JoinView: View {

    @State private var name = ""
    @State private var roomId = ""
    @State private var id = UUID().uuidString
    @State private var goRoom = false
    
    

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {

                TextField("Enter your name", text: $name)
                    .padding(25)
                    .overlay(
                        RoundedRectangle(cornerRadius: 20)
                            .stroke(style: StrokeStyle(lineWidth: 1))
                    )

                TextField("Enter room id", text: $roomId)
                    .padding(25)
                    .overlay(
                        RoundedRectangle(cornerRadius: 20)
                            .stroke(style: StrokeStyle(lineWidth: 1))
                    )
                Button("Join Room") {
                    goRoom = true
                }
                .disabled(name.isEmpty || roomId.isEmpty)
                .padding(25)
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(style: StrokeStyle(lineWidth: 1))
                )
            }
            .padding()
            .navigationDestination(isPresented: $goRoom) {
                HomeView(roomId: roomId,name: name)
            }
            .onAppear {
                SignalingService.shared.connect()
            }

        }
       
    }
}


#Preview {
    JoinView()
}
