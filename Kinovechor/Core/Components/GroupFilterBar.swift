//
//  GroupFilterBar.swift
//  Kinovechor
//
//  Created by Свят on 26.11.26.
//

import SwiftUI

struct GroupFilterBar: View {
    @Binding var showFilterSheet : Bool
    @Binding var sortOption : SortOption
    @Binding var selectedGroup : GroupType?
    
    let hasActiveFilters : Bool
    
    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                // Filter button
                Button(action: {
                    showFilterSheet = true
                }) {
                    HStack(spacing: 8) {
                        Image(systemName: hasActiveFilters ? "line.3.horizontal.decrease.circle.fill" : "line.3.horizontal.decrease.circle")
                        Text("Фильтры")
                    }
                    .font(.subheadline)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(Capsule()
                        .fill(hasActiveFilters ? Color.accentColor : Color(.secondarySystemBackground)))
                    .foregroundStyle(hasActiveFilters ? Color.white : Color.primary)
                }
                .buttonStyle(.plain)
                
                // Sort button
                Menu {
                    Picker("Сортировка", selection: $sortOption) {
                        ForEach(SortOption.allCases) { option in
                            Text(option.id).tag(option)
                        }
                    }
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "arrow.up.arrow.down")
                        if sortOption != .defaultOrder {
                            Text(sortOption.id)
                        }
                    }
                    .font(.subheadline)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(
                        Capsule()
                            .fill(sortOption != .defaultOrder ? Color.accentColor : Color(.secondarySystemBackground))
                    )
                    .foregroundStyle(sortOption != .defaultOrder ? Color.white : Color.primary)
                }
                
                // Groups
                GroupFilterChip(title: "Все", tint: .accentColor, isSelected: selectedGroup == nil) {
                    selectedGroup = nil
                }
                
                ForEach(GroupType.allCases) { group in
                    GroupFilterChip(title: group.id, tint: group.color, isSelected: selectedGroup == group) {
                        selectedGroup = (selectedGroup == group) ? nil : group
                    }
                }
            }
            .padding(.horizontal)
            .padding(.vertical, 8)
        }
    }
}
