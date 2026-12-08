//
//  PickerTypeOfChooseLibraryItemView.swift
//  Kinovechor
//
//  Created by Свят on 25.11.26.
//

import SwiftUI

struct ItemSelectionModeView: View {
    @EnvironmentObject var roomManager : RoomManager
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 12) {
                    NavigationLink {
                        SelectLibraryItemView()
                            .environmentObject(roomManager)
                    } label: {
                        ItemSelectionMethodCard(systemImage: "magnifyingglass", title:  "Выбрать вручную", description: "Открывается список и выбирается конкретный фильм или сериал.")
                    }
                    .buttonStyle(.plain)
                }
                .padding(16)
            }
            .navigationBarTitle("Как выбирать?", displayMode: .inline)
        }
    }
}

#Preview {
    ItemSelectionModeView()
        .environmentObject(RoomManager())
}
