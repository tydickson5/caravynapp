//
//  PendingPostElement.swift
//  caravyn
//
//  Created by Ty Dickson on 12/14/26.
//

import SwiftUI

struct PendingPostElement: View {
    let pending: PendingPost

    @State private var image: UIImage?
    @State private var showRemoveAlert = false

    private var hasFailed: Bool { pending.attempts > 0 }

    var body: some View {
        Color.clear
            .aspectRatio(9.0 / 16.0, contentMode: .fit)      // cell size comes from the grid column
            .overlay {
                ZStack {
                    if let image {
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFill()
                    } else {
                        Color.gray.opacity(0.3)
                    }

                    Color.black.opacity(0.4)

                    VStack(spacing: 6) {
                        if hasFailed {
                            Image(systemName: "exclamationmark.triangle.fill")
                                .foregroundStyle(.yellow)
                            Text("Failed")
                                .font(.caption2.weight(.semibold))
                        } else {
                            ProgressView().tint(.white)
                            Text("Uploading")
                                .font(.caption2.weight(.semibold))
                        }
                    }
                    .foregroundStyle(.white)
                }
            }
            .overlay(alignment: .bottomLeading) {
                if pending.media_type == "video" {
                    Image(systemName: "play.fill")
                        .font(.caption2)
                        .foregroundStyle(.white)
                        .padding(5)
                        .background(Circle().fill(.black.opacity(0.5)))
                        .padding(6)
                }
            }
            .overlay(alignment: .topTrailing) {
                Button {
                    showRemoveAlert = true
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.title3)
                        .symbolRenderingMode(.palette)
                        .foregroundStyle(.white, .black.opacity(0.6))
                }
                .padding(6)
            }
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .shadow(color: .black.opacity(0.15), radius: 4, y: 2)
            .task { image = PendingPostService.shared.previewImage(for: pending) }
            .alert("Remove this post?", isPresented: $showRemoveAlert) {
                Button("Remove", role: .destructive) {
                    PendingPostService.shared.remove(pending)
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("This post hasn't finished uploading and will be deleted.")
            }
    }
}
