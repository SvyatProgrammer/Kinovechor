//
//  SelectedItemRatedSheetView.swift
//  Kinovechor
//
//  Created by Свят on 28.11.26.
//

import SwiftUI

struct SelectedItemRatedSheetView: View {
    @EnvironmentObject var roomManager : RoomManager
    @Environment(\.dismiss) private var dismiss
    
    @State private var rating : Double = 0.0
    @State private var showErrorAlert = false
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Оценка компании") {
                    HStack {
                        Image(systemName: HeartRating.heartFillSystemName)
                            .foregroundColor(HeartRating.heartColor(rating: rating))
                        Text("\(rating, specifier: "%.0f") / 10")
                    }
                    .frame(maxWidth: .infinity)
                    .font(.title2)
                    .bold()
                    HStack {
                        Spacer()
                        HeartRating(rating: $rating)
                        Spacer()
                    }
                }
            }
            .navigationTitle("Оценка")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Отменить") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    if roomManager.isUpdateLibraryItem {
                        ProgressView()
                    } else {
                        Button("Сохранить") {
                            guard let item = roomManager.selectedLibraryItem else { return }
                            
                            let newItem = LibraryItem(
                                id: item.id,
                                title: item.title,
                                posterPath: item.posterPath,
                                mediaType: item.mediaType,
                                year: item.year,
                                voteAverage: item.voteAverage,
                                genreIds: item.genreIds,
                                overview: item.overview,
                                status: WatchStatus.watched.id,
                                group: item.group,
                                comment: item.comment,
                                rating: rating,
                                watchedDate: Date().timeIntervalSince1970,
                                watchedSeason: item.watchedSeason,
                                watchedEpisode: item.watchedEpisode,
                                watchedMinutes: item.watchedMinutes
                            )
                            
                            roomManager.updateLibraryItem(item: newItem) { success in
                                if success {
                                    roomManager.removeSelectedLibraryItem() { success in
                                        if success { dismiss() }
                                        else { showErrorAlert = true }
                                    }
                                    dismiss()
                                } else {
                                    showErrorAlert = true
                                }
                            }
                        }
                    }
                }
            }
            .alert("Ошибка", isPresented: $showErrorAlert) {
                Button("ОК", role: .cancel) {}
            } message: {
                Text("Не удалось сохранить.")
            }
        }
    }
}

#Preview {
    SelectedItemRatedSheetView()
        .environmentObject(RoomManager())
}
