//
//  ChatViews.swift
//  ChatApp_Socket
//
//  Created by Sumit Raj Chingari on 10/02/26.
//

import SwiftUI

struct ChatViews: View {

    @StateObject private var viewModel: ChatViewModel
    @State private var text = ""

    init(roomId: String, name: String,id:String) {
        _viewModel = StateObject(
            wrappedValue: ChatViewModel(roomId: roomId, name: name, id: id)
        )
    }

    var body: some View {
        VStack {

            List(viewModel.messages) { msg in
                HStack {
                    if msg.myId == viewModel.myId{
                        Spacer()

                        Text(msg.message)
                            .padding(10)
                            .background(Color.blue)
                            .foregroundColor(.white)
                            .cornerRadius(12)
                    } else {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(msg.name)
                                .font(.caption)
                                .foregroundColor(.gray)

                            Text(msg.message)
                                .padding(10)
                                .background(Color.gray.opacity(0.2))
                                .cornerRadius(12)
                        }

                        Spacer()
                    }
                }
                .listRowSeparator(.hidden)
            }
            .listStyle(.plain)

            HStack {
                TextField("Messages...", text: $text)
                    .padding(25)
                    .overlay(
                        RoundedRectangle(cornerRadius: 20)
                            .stroke(style: StrokeStyle(lineWidth: 1))
                    )

                Button {
                    viewModel.send(text)
                    text = ""
                } label : {
                    Image(systemName: "paperplane.fill")
                        .resizable()
                        .frame(width: 30, height: 30)
                        .padding(20)
                        .background(.green)
                        .foregroundStyle(Color.black)
                        .clipShape(Circle())
                        .rotationEffect(Angle(degrees: 45))
                    

                }
            }
            .padding()
        }
    }
}


#Preview {
    ChatViews(roomId: "123", name: "Sumit", id: "123")
}
