//
//  ShareTripElement.swift
//  caravyn
//
//  Created by Ty Dickson on 12/10/26.
//

import SwiftUI

struct ShareTripElement: View {
    let trip: Trip
    let image: Post?

    @State private var previewImage: Image?

    private var shareURL: URL {
        URL(string: "https://caravyn.com/trip/\(trip.id)")!
    }

    var body: some View {
        HStack {
            if let previewImage {
                ShareLink(
                    item: shareURL,
                    subject: Text(trip.name),
                    message: Text("Check out my trip on Caravyn"),
                    preview: SharePreview(trip.name, image: previewImage)
                ) {
                    Image(systemName: "square.and.arrow.up")
                }
            } else {
                ShareLink(
                    item: shareURL,
                    subject: Text(trip.name),
                    message: Text("Check out my trip on Caravyn")
                ) {
                    Image(systemName: "square.and.arrow.up")
                }
            }
        }
        .task(id: image?.id) {
            guard let urlString = image?.media_url,      // change to your real Post field name
                  let url = URL(string: urlString),
                  let (data, _) = try? await URLSession.shared.data(from: url),
                  let ui = UIImage(data: data) else { return }
            previewImage = Image(uiImage: ui)
        }
    }
}
