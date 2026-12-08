//
//  MainView.swift
//  Kinovechor
//
//  Created by Свят on 5.11.26.
//

import SwiftUI

struct MainView: View {
    @EnvironmentObject var roomManager : RoomManager
    @StateObject private var router = MainViewNavigationRoute()
    
    private var selectedLibraryItem : LibraryItem? {
        roomManager.selectedLibraryItem ?? nil
    }
    
    var body: some View {
        NavigationStack(path: $router.path) {
            VStack {
                if roomManager.isFetchSelectedLibraryItem {
                  ProgressView()
                } else if let item = selectedLibraryItem {
                    SelectedItemView(item: item)
                } else {
                    VStack(spacing: 20) {
                        ZStack {
                            Circle()
                                .fill(Color.accentColor.opacity(0.12))
                                .frame(width: 112, height: 112)
                            Image(systemName: "popcorn.fill")
                                .font(.system(size: 48))
                                .foregroundColor(.accentColor)
                        }
                        
                        VStack(spacing: 6) {
                            Text("Время кино")
                                .font(.title3.weight(.semibold))
                            
                            Text("Подберём фильм или сериал для просмотра")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                                .multilineTextAlignment(.center)
                                .padding(.horizontal, 32)
                        }
                        
                        NavigationLink(value: AppRoute.selectionMode) {
                            Text("Выбрать")
                                .font(.headline)
                                .padding(.horizontal, 32)
                                .padding(.vertical, 12)
                        }
                        .buttonStyle(.borderedProminent)
                    }
                }
            }
            .navigationDestination(for: AppRoute.self) { route in
                switch route {
                case .selectionMode:
                    ItemSelectionModeView()
                case .manualSelect:
                    SelectLibraryItemView()
                        .environmentObject(roomManager)
                        .environmentObject(router)
                case .itemDetail(let item):
                    LibraryDetailView(initialItem: item, isCanEditing: false)
                        .environmentObject(roomManager)
                }
            }
            .navigationTitle("Главная")
            .navigationBarTitleDisplayMode(.inline)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .onAppear {
                roomManager.fetchRoomLibrary()
                roomManager.fetchSelectedLibraryItem()
            }
        }
    }
}

#Preview {
    MainView()
        .environmentObject(RoomManager())
}
