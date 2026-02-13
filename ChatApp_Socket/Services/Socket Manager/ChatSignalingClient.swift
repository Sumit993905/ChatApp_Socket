//
//  ChatSignalingClient.swift
//  ChatApp_Socket
//
//  Created by Sumit Raj Chingari on 10/02/26.
//

import Foundation
import SocketIO

final class ChatSignalingClient {

    static let shared = ChatSignalingClient()

    private let manager: SocketManager
    private let socket: SocketIOClient
    
    let id = UUID().uuidString
    
    private init() {
        let url = URL(string: "https://maneuverable-cognatic-jaydon.ngrok-free.dev")! 
        manager = SocketManager(
            socketURL: url,
            config: [.log(true), .compress, .forceWebsockets(true)]
        )
        socket = manager.defaultSocket
    }

    func connect() {
        socket.connect()
    }

    func joinRoom(roomId: String, name: String,id : String) {
        socket.emit("join-room", [
            "roomId": roomId,
            "name": name,
            "id" : id
        ])
    }

    func sendMessage(roomId: String, message: String) {
        socket.emit("chat-message", [
            "roomId": roomId,
            "message": message
        ])
    }

    func onMessage(_ completion: @escaping (String, String,String) -> Void) {
        socket.off("chat-message")
        socket.on("chat-message") { data, _ in
            guard
                let dict = data.first as? [String: Any],
                let name = dict["name"] as? String,
                let message = dict["message"] as? String,
                let id = dict["id"] as? String
            else { return }

            completion(name, message,id)
        }
    }
}

