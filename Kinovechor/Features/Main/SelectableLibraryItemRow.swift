//
//  ManualChooseLibraryItemRow.swift
//  Kinovechor
//
//  Created by Свят on 27.11.26.
//

import SwiftUI

struct SelectableLibraryItemRow: View {
    @EnvironmentObject var roomManager : RoomManager
    @EnvironmentObject var router : MainViewNavigationRoute
    
    @State private var showErrorAlert = false
    
    let item : LibraryItem
    
    var body: some View {
        Button {
            roomManager.saveSelectedLibraryItem(item: item) { success in
                if success {
                    router.popToRoot()
                } else {
                    showErrorAlert = true
                }
            }
        } label: {
            LibraryItemCard(item: item)
        }
        .alert("Ошибка", isPresented: $showErrorAlert) {
            Button("ОК", role: .cancel) {}
        } message: {
            Text("Не удалось сохранить выбор. Попробуй еще раз.")
        }
    }
}
