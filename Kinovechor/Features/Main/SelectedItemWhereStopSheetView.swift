//
//  SelectedItemWhereStopSheetView.swift
//  Kinovechor
//
//  Created by Свят on 3.12.26.
//

import SwiftUI

struct SelectedItemWhereStopSheetView: View {
    @EnvironmentObject var roomManager: RoomManager
    @Environment(\.dismiss) private var dismiss

    @State private var season: Int = 1
    @State private var episode: Int = 1
    @State private var hours: Int = 0
    @State private var minutes: Int = 1
    @State private var showErrorAlert = false

    var body: some View {
        NavigationStack {
            Form {
                if let item = roomManager.selectedLibraryItem {
                    Section(item.mediaType == "tv" ? "Сезон/Серия" : "Время") {
                        if item.mediaType == "tv" {
                            HStack {
                                Picker("Сезон", selection: $season) {
                                    ForEach(1...200, id: \.self) { number in
                                        Text("Сезон \(number)")
                                            .tag(number)
                                    }
                                }
                                .pickerStyle(.wheel)
                                Picker("Серия", selection: $episode) {
                                    ForEach(1...1000, id: \.self) { number in
                                        Text("Серия \(number)")
                                            .tag(number)
                                    }
                                }
                                .pickerStyle(.wheel)
                            }
                        } else {
                            HStack {
                                Picker("Час", selection: $hours) {
                                    ForEach(0...5, id: \.self) { number in
                                        Text("Час \(number)")
                                            .tag(number)
                                    }
                                }
                                .pickerStyle(.wheel)
                                
                                Picker("Минута", selection: $minutes) {
                                    ForEach(1...60, id: \.self) { number in
                                        Text("Минута \(number)")
                                            .tag(number)
                                    }
                                }
                                .pickerStyle(.wheel)
                            }
                        }
                    }
                } else {
                    Text("Непредвиденная ошибка. Обновите страницу.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }
            }
            .navigationTitle("Где остановились?")
            .navigationBarTitleDisplayMode(.inline)
            .onAppear {
                if let item = roomManager.selectedLibraryItem {
                    season = item.watchedSeason ?? 1
                    episode = item.watchedEpisode ?? 1

                    let totalMinutes = item.watchedMinutes ?? 1
                    hours = min(5, totalMinutes / 60)
                    minutes = totalMinutes % 60
                }
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Отмена") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    if roomManager.isUpdateLibraryItem {
                        ProgressView()
                    } else {
                        Button("Сохранить") {
                            guard let item = roomManager.selectedLibraryItem else { return }
                            
                            let totalMinutes = (hours * 60) + minutes
                            let isTV = item.mediaType == "tv"
                            
                            let watchedSeason: Int? = (season > 0 && isTV) ? season : nil
                            let watchedEpisode: Int? = (episode > 0 && isTV) ? episode : nil
                            let watchedMinutes: Int? = (totalMinutes > 0 && !isTV) ? totalMinutes : nil
                            
                            let newItem = LibraryItem(
                                id: item.id,
                                title: item.title,
                                posterPath: item.posterPath,
                                mediaType: item.mediaType,
                                year: item.year,
                                voteAverage: item.voteAverage,
                                genreIds: item.genreIds,
                                overview: item.overview,
                                status: WatchStatus.watching.id,
                                group: item.group,
                                comment: item.comment,
                                rating: item.rating,
                                watchedDate: item.watchedDate,
                                watchedSeason: watchedSeason,
                                watchedEpisode: watchedEpisode,
                                watchedMinutes: watchedMinutes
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
    SelectedItemWhereStopSheetView()
        .environmentObject(RoomManager())
}
