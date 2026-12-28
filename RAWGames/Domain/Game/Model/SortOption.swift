//
//  SortOption.swift
//  RAWGames
//
//  Created by Hardik Mehta on 29/11/26.
//

internal import Foundation

enum SortOption : String, Identifiable, CaseIterable {
    case ratings
    case name
    case releaseDate

    var id: SortOption { self }

    var title: String {
        switch self {
        case .ratings: return "Rating"
        case .name: return "Name"
        case .releaseDate: return "Release date"
        }
    }
}

extension Array where Element == Game {
    func sorted(by option: SortOption) -> [Game] {
        switch option {
        case .name:
            return sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
        case .ratings:
            return sorted { $0.rating > $1.rating }
        case .releaseDate:
            return sorted { ($0.released ?? "") > ($1.released ?? "") }
        }
    }
}
