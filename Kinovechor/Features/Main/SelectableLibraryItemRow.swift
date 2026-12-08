//
//  ManualChooseLibraryItemRow.swift
//  Kinovechor
//
//  Created by Свят on 27.11.26.
//

import SwiftUI

struct SelectableLibraryItemRow: View {
    let item : LibraryItem
    
    var body: some View {
        Button {
            // Choose item
        } label: {
            LibraryItemCard(item: item)
        }
    }
}
