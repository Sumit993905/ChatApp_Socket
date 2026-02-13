import Foundation
import SocketIO

final class SignalingService {

    static let shared = SignalingService()

    private let manager: SocketManager
    private let socket: SocketIOClient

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

    // MARK: - ROOM

    func joinRoom(roomId: String, name: String, id: String) {
        socket.emit("join-room", [
            "roomId": roomId,
            "name": name,
            "id": id
        ])
    }
    
    /// 🔥 IMPORTANT FOR GROUP CALL
    func leaveRoom(roomId: String, id: String) {
        socket.emit("leave-room", [
            "roomId": roomId,
            "id": id
        ])
    }

    /// 🔥 Listen when someone leaves (Group Safe)
    func onUserLeft(_ completion: @escaping (String) -> Void) {
        socket.off("user-left")
        socket.on("user-left") { data, _ in
            guard let dict = data.first as? [String: Any],
                  let id = dict["id"] as? String else { return }
            
            completion(id)
        }
    }

    // MARK: - CHAT

    func sendMessage(roomId: String, message: String) {
        socket.emit("chat-message", [
            "roomId": roomId,
            "message": message
        ])
    }

    func onMessage(_ completion: @escaping (String, String, String) -> Void) {
        socket.off("chat-message")
        socket.on("chat-message") { data, _ in
            guard
                let dict = data.first as? [String: Any],
                let name = dict["name"] as? String,
                let message = dict["message"] as? String,
                let id = dict["id"] as? String
            else { return }

            completion(name, message, id)
        }
    }

    // MARK: - WEBRTC SIGNALING

    func sendOffer(roomId: String, offer: [String: Any]) {
        socket.emit("call-offer", [
            "roomId": roomId,
            "offer": offer
        ])
    }

    func onOffer(_ completion: @escaping ([String: Any]) -> Void) {
        socket.off("call-offer")
        socket.on("call-offer") { data, _ in
            if let dict = data.first as? [String: Any],
               let offer = dict["offer"] as? [String: Any] {
                completion(offer)
            }
        }
    }

    func sendAnswer(roomId: String, answer: [String: Any]) {
        socket.emit("call-answer", [
            "roomId": roomId,
            "answer": answer
        ])
    }

    func onAnswer(_ completion: @escaping ([String: Any]) -> Void) {
        socket.off("call-answer")
        socket.on("call-answer") { data, _ in
            if let dict = data.first as? [String: Any],
               let answer = dict["answer"] as? [String: Any] {
                completion(answer)
            }
        }
    }

    func sendIceCandidate(roomId: String, candidate: [String: Any]) {
        socket.emit("ice-candidate", [
            "roomId": roomId,
            "candidate": candidate
        ])
    }

    func onIceCandidate(_ completion: @escaping ([String: Any]) -> Void) {
        socket.off("ice-candidate")
        socket.on("ice-candidate") { data, _ in
            if let dict = data.first as? [String: Any],
               let candidate = dict["candidate"] as? [String: Any] {
                completion(candidate)
            }
        }
    }
    
    func sendEndCall(roomId: String) {
        socket.emit("end-call", [
            "roomId": roomId
        ])
    }

    func onEndCall(_ completion: @escaping () -> Void) {
        socket.on("end-call") { _, _ in
            completion()
        }
    }

}
