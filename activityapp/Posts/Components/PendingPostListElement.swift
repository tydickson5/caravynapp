//
//  PendingPostListElement.swift
//  caravyn
//
//  Created by Ty Dickson on 12/14/26.
//

import SwiftUI

struct PendingPostListElement: View {
    
    var posts: [PendingPost]
    
    var body: some View {
        if(!posts.isEmpty){
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text("Uploading (\(posts.count))")
                        .font(.title3)
                    Spacer()
                    Button {
                        PostUploadQueue.shared.retryAll()
                        ToastManager.shared.success("Retrying uploads")
                    } label: {
                        Label("Retry all", systemImage: "arrow.clockwise")
                            .font(.subheadline)
                    }
                }

                LazyVGrid(
                    columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: 3),
                    spacing: 10
                ) {
                    ForEach(posts, id: \.id) { pending in
                        PendingPostElement(pending: pending)
                    }
                }
            }
            .padding(.vertical, 10)
        }
    }
}
