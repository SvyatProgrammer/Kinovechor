//
//  PickerTypeOfChooseLibraryItemView.swift
//  Kinovechor
//
//  Created by Свят on 25.11.26.
//

import SwiftUI

struct ItemSelectionModeView: View {
    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                NavigationLink(value: AppRoute.manualSelect) {
                    ItemSelectionMethodCard(systemImage: "magnifyingglass", title:  "Выбрать вручную", description: "Открывается список и выбирается конкретный фильм или сериал.")
                }
                .buttonStyle(.plain)
            }
            .padding(16)
        }
        .navigationBarTitle("Как выбирать?", displayMode: .inline)
    }
}

#Preview {
    NavigationStack {
        ItemSelectionModeView()
    }
    .environmentObject(RoomManager())
}
