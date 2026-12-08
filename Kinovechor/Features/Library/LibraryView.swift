//
//  LibraryView.swift
//  Kinovechor
//
//  Created by Свят on 5.11.26.
//

import SwiftUI

struct LibraryView: View {
    @EnvironmentObject var roomManager : RoomManager
    
    @State private var selectedGroup : GroupType? = nil
    @State private var showFilterSheet = false
    
    // Search params
    @State private var searchQuery : String = ""
    
    // Filter params
    @State private var selectedStatus : WatchStatus? = nil
    @State private var selectedYear : String? = nil
    @State private var selectedMediaType : String? = nil
    @State private var selectedGenreId : Int? = nil
    @State private var minVoteText = ""
    @State private var maxVoteText = ""
    @State private var minRatingText = ""
    @State private var maxRatingText = ""
    
    // Sort params
    @State private var sortOption : SortOption = .defaultOrder
    
    private var filtredItems : [LibraryItem] {
        let trimmedQuery = searchQuery.trimmingCharacters(in: .whitespacesAndNewlines)
        let minVote = Double(minVoteText.replacingOccurrences(of: ",", with: "."))
        let maxVote = Double(maxVoteText.replacingOccurrences(of: ",", with: "."))
        let minRating = Double(minRatingText.replacingOccurrences(of: ",", with: "."))
        let maxRating = Double(maxRatingText.replacingOccurrences(of: ",", with: "."))
        
        let filtred = roomManager.roomLibraryItems.filter { item in
            if !trimmedQuery.isEmpty, !item.title.localizedCaseInsensitiveContains(trimmedQuery) { return false }
            
            if let selectedGroup, item.group != selectedGroup.id { return false }
            if let selectedStatus, item.status != selectedStatus.id { return false }
            if let selectedYear, item.year != selectedYear { return false }
            
            if let selectedMediaType {
                let type = item.mediaType ?? "movie"
                if type != selectedMediaType { return false }
            }
            
            if let selectedGenreId {
                guard let ids = item.genreIds, ids.contains(selectedGenreId) else { return false }
            }
            
            if let minVote {
                guard let vote = item.voteAverage, vote >= minVote else { return false }
            }
            if let maxVote {
                guard let vote = item.voteAverage, vote <= maxVote else { return false }
            }
            
            if let minRating {
                guard let rating = item.rating, rating > 0, rating >= minRating else { return false }
            }
            if let maxRating {
                guard let rating = item.rating, rating > 0, rating <= maxRating else { return false }
            }
            
            return true
        }
        
        switch sortOption {
        case .defaultOrder:
            return filtred
        case .titleAsc:
            return filtred.sorted {
                $0.title.localizedStandardCompare($1.title) == .orderedAscending
            }
        case .titleDesc:
            return filtred.sorted {
                $0.title.localizedStandardCompare($1.title) == .orderedDescending
            }
        case .tmdbRating:
            return filtred.sorted {
                ($0.voteAverage ?? -1) > ($1.voteAverage ?? -1)
            }
        case .roomRating:
            return filtred.sorted {
                ($0.rating ?? -1) > ($1.rating ?? -1)
            }
        }
    }
    
    private var hasActiveFilters : Bool {
        selectedStatus != nil ||
        selectedYear != nil ||
        selectedMediaType != nil ||
        selectedGenreId != nil ||
        !minVoteText.isEmpty ||
        !maxVoteText.isEmpty ||
        !minRatingText.isEmpty ||
        !maxRatingText.isEmpty
    }
    
    var body: some View {
        NavigationStack {
            Group {
                if roomManager.currentRoomId == nil {
                    Text("Вы не состоите в комнате")
                        .foregroundColor(.secondary)
                } else if roomManager.isFetchRoomLibrary {
                    ProgressView()
                } else if roomManager.roomLibraryItems.isEmpty {
                    Text("Библиотека комнаты пуста.\nДобавьте фильмы из списка свайпом вправо.")
                        .multilineTextAlignment(.center)
                        .foregroundColor(.secondary)
                        .padding()
                } else {
                    VStack {
                        GroupFilterBar(showFilterSheet: $showFilterSheet, sortOption: $sortOption, selectedGroup: $selectedGroup, hasActiveFilters: hasActiveFilters)
                        
                        if filtredItems.isEmpty {
                            if !searchQuery.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                                Spacer()
                                Text("По запросу «\(searchQuery)» ничего не найдено")
                                    .foregroundColor(.secondary)
                                    .multilineTextAlignment(.center)
                                    .padding()
                                Spacer()
                            } else {
                                Spacer()
                                Text("Ничего не найдено")
                                    .foregroundColor(.secondary)
                                    .multilineTextAlignment(.center)
                                    .padding()
                                Spacer()
                            }
                        } else {
                            List {
                                ForEach(filtredItems) { item in
                                    LibraryItemRow(item: item)
                                        .environmentObject(roomManager)
                                }
                                .onDelete { indexSet in
                                    indexSet.forEach { index in
                                        let item = filtredItems[index]
                                        roomManager.removeItemFromLibrary(itemId: item.id) { _ in }
                                    }
                                }
                            }
                            .refreshable {
                                roomManager.fetchRoomLibrary()
                            }
                            .listStyle(.plain)
                        }
                    }
                }
            }
            .navigationTitle("Фильмотека")
            .searchable(text: $searchQuery, prompt: "Название фильма...")
            .onAppear {
                roomManager.fetchRoomLibrary()
            }
            .sheet(isPresented: $showFilterSheet) {
                LibraryFilterSheetView(items: roomManager.roomLibraryItems, selectedStatus: $selectedStatus, selectedYear: $selectedYear, selectedMediaType: $selectedMediaType, selectedGenreId: $selectedGenreId, minVoteText: $minVoteText, maxVoteText: $maxVoteText, minRatingText: $minRatingText, maxRatingText: $maxRatingText)
            }
        }
    }

}

#Preview {
    LibraryView()
        .environmentObject(RoomManager())
}
