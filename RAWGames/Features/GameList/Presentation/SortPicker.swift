//
//  SortPicker.swift
//  RAWGames
//
//  Created by Hardik Mehta on 25/12/26.
//

import SwiftUI

struct SortPicker: View {
    let selection: SortOption
    let onSelect: (SortOption) -> Void
    
    var body: some View {
        Menu {
            Picker(
                "Sort by",
                selection:
                    Binding<SortOption>(get: { selection }, set: onSelect)
            ) {
                ForEach(SortOption.allCases) { option in
                    Text(option.title).tag(option)
                }
            }
        } label: {
            Image(systemName: "arrow.up.arrow.down")
        }
    }
}
