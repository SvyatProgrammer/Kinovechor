//
//  SelectedItemView.swift
//  Kinovechor
//
//  Created by Свят on 27.11.26.
//

import SwiftUI

struct SelectedItemView: View {
    @EnvironmentObject var roomManager : RoomManager
    
    @State private var isShowRatedView = false
    @State private var isShowWhereStopView = false
    
    let item : LibraryItem
    
    var body: some View {
        VStack(spacing: 20) {
            Spacer(minLength: 8)
            
            // Постер по центру
            NavigationLink(value: AppRoute.itemDetail(item)) {
                AsyncImage(url: item.posterURL) { phase in
                    switch phase {
                    case .empty:
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .fill(Color(.systemGray6))
                            .overlay(ProgressView())
                    case .success(let image):
                        image
                            .resizable()
                            .scaledToFill()
                    case .failure:
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .fill(Color(.systemGray6))
                            .overlay(
                                Image(systemName: "film")
                                    .font(.largeTitle)
                                    .foregroundStyle(.secondary)
                            )
                    @unknown default:
                        EmptyView()
                    }
                }
                .frame(width: 190, height: 285)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                .shadow(color: .black.opacity(0.12), radius: 12, x: 0, y: 6)
            }
            
            // Краткая информация о фильме / сериале
            VStack(spacing: 8) {
                Text(item.title)
                    .font(.title2.weight(.bold))
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .padding(.horizontal, 24)
                
                HStack(spacing: 10) {
                    if !item.year.isEmpty {
                        Text(item.year)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    
                    if let rating = item.voteAverage, rating > 0 {
                        HStack(spacing: 4) {
                            Image(systemName: "star.fill")
                                .foregroundStyle(.yellow)
                                .font(.caption)
                            Text(String(format: "%.1f", rating))
                                .font(.subheadline.weight(.semibold))
                        }
                    }
                    
                    if item.mediaType == "tv" {
                        Text("Сериал")
                            .font(.caption.weight(.medium))
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(Color.purple.opacity(0.15))
                            .foregroundStyle(.purple)
                            .clipShape(Capsule())
                    }
                }
            }
            
            // Кнопки
            VStack(spacing: 12) {
                HStack(spacing: 12) {
                    Button {
                        isShowWhereStopView = true
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: "play.circle")
                            Text("Где остановились?")
                                .lineLimit(1)
                                .minimumScaleFactor(0.85)
                        }
                        .font(.subheadline.weight(.semibold))
                        .frame(maxWidth: .infinity)
                        .frame(height: 44)
                    }
                    .buttonStyle(.borderedProminent)

                    Button {
                        isShowRatedView = true
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: "heart")
                            Text("Оценить")
                                .lineLimit(1)
                        }
                        .font(.subheadline.weight(.semibold))
                        .frame(maxWidth: .infinity)
                        .frame(height: 44)
                    }
                    .buttonStyle(.bordered)
                }

                Button {
                    roomManager.removeSelectedLibraryItem { success in
                        if success { }
                    }
                } label: {
                    Text("Выбрать заново")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                }
                .buttonStyle(.bordered)
            }
            .padding(.horizontal, 20)
            
            Spacer()
        }
        .sheet(isPresented: $isShowRatedView) {
            SelectedItemRatedSheetView()
                .environmentObject(roomManager)
        }
        .sheet(isPresented: $isShowWhereStopView) {
            SelectedItemWhereStopSheetView()
                .environmentObject(roomManager)
        }
    }
}
