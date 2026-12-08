//
//  LibraryItemRow.swift
//  Kinovechor
//
//  Created by Свят on 10.11.26.
//

import SwiftUI

struct LibraryItemRow : View {
    @EnvironmentObject var roomManager : RoomManager
    var item : LibraryItem
    
    var body: some View {
        NavigationLink(destination: LibraryDetailView(initialItem: item)
            .environmentObject(roomManager)
        ) {
            LibraryItemCard(item: item)
        }
    }
}

#Preview {
    LibraryItemRow(item: LibraryItem(id: 0, title: "Test", posterPath: "/7ABzbWhBzp4YjkXziGl77HmPa1h.jpg", mediaType: "tv", year: "2027", voteAverage: 6.3, genreIds: [1,2,3], overview: "Some overview", status: WatchStatus.planned.id, group: GroupType.main.id, comment: "Some comment"))
        .environmentObject(RoomManager())
}
