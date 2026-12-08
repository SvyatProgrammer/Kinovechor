//
//  NavigationRoute.swift
//  Kinovechor
//
//  Created by Свят on 3.12.26.
//

import SwiftUI
import Combine

enum AppRoute : Hashable {
    case selectionMode
    case manualSelect
    case itemDetail(LibraryItem)
}

@MainActor
final class MainViewNavigationRoute : ObservableObject {
    @Published var path = NavigationPath()
    
    func push(_ route : AppRoute) {
        path.append(route)
    }
    
    func pop() {
        guard !path.isEmpty else { return }
        path.removeLast()
    }
    
    func popToRoot() {
        path = NavigationPath()
    }
}
