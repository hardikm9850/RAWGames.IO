//
//  FakeFavouritesRepository.swift
//  RAWGamesTests
//
//  Created by Hardik Mehta on 26/12/26.
//

import Foundation
@testable import RAWGames

final class FakeFavouritesRepository: FavouritesRepository, @unchecked Sendable {
    var favouriteIds: Set<Int>
    var errorToThrow: Error?
    private(set) var toggledIds: [Int] = []

    init(favouriteIds: Set<Int> = []) {
        self.favouriteIds = favouriteIds
    }

    func fetchFavourites() async throws -> [Game] {
        if let errorToThrow { throw errorToThrow }
        return favouriteIds.sorted().map { makeGame(id: $0, name: "Game \($0)") }
    }

    func addFavourite(id: Int) async throws {
        if let errorToThrow { throw errorToThrow }
        favouriteIds.insert(id)
    }

    func removeFavourite(id: Int) async throws {
        if let errorToThrow { throw errorToThrow }
        favouriteIds.remove(id)
    }

    func isFavourite(id: Int) async throws -> Bool {
        if let errorToThrow { throw errorToThrow }
        return favouriteIds.contains(id)
    }

    func toggleFavourite(id: Int) async throws -> Bool {
        if let errorToThrow { throw errorToThrow }
        toggledIds.append(id)
        if favouriteIds.contains(id) {
            favouriteIds.remove(id)
            return false
        } else {
            favouriteIds.insert(id)
            return true
        }
    }
}
