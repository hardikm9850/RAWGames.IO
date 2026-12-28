//
//  FavouritesStore.swift
//  RAWGames
//
//  Created by Hardik Mehta on 12/12/26.
//

import Foundation

@Observable
@MainActor
final class FavouritesStore {

    private(set) var ids: Set<Int> = []
    private let repository: FavouritesRepository

    init(repository: FavouritesRepository) {
        self.repository = repository
    }

    func isFavourite(_ id: Int) -> Bool {
        return ids.contains(id)
    }

    func load() async {
        do {
            let games = try await repository.fetchFavourites()
            let favIds = games.map { $0.id }
            ids = Set(favIds)
        } catch {
            print("Error loading favourites \(error)")
        }
    }

    func toggle(id: Int) async {
        guard let isFavourited = try? await repository.toggleFavourite(id: id) else { return }
        if isFavourited {
            ids.insert(id)
        } else {
            ids.remove(id)
        }
    }
    
    func remove(id: Int) async {
        do {
            try await repository.removeFavourite(id: id)
            ids.remove(id)
        } catch {
            print("Error removing favourite \(error)")
        }
    }
}
