//
//  ChatViewModellll.swift
//  ChatApp_Socket
//
//  Created by Sumit Raj Chingari on 10/02/26.
//

import Foundation
import Combine


struct ChatMessage: Identifiable {
    let id = UUID()
    let name: String
    let message: String
    let myId : String
}


final class ChatViewModel: ObservableObject {

    @Published var messages: [ChatMessage] = []

    let myName: String   
    var myId : String

    private let roomId: String

    init(roomId: String, name: String,id:String) {
        self.roomId = roomId
        self.myName = name
        self.myId = id

        SignalingService.shared.onMessage { [weak self] name, message,id in
            DispatchQueue.main.async {
                self?.messages.append(
                    ChatMessage(name: name, message: message , myId: id)
                )
            }
        }

        SignalingService.shared.connect()
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            SignalingService.shared.joinRoom(
                    roomId: roomId,
                    name: name,
                    id: self.myId
                )
            }
    }

    func send(_ text: String) {
        SignalingService.shared.sendMessage(
            roomId: roomId,
            message: text
        )
    }
}
