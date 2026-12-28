//
//  FakeGamesCache.swift
//  RAWGames
//
//  Created by Hardik Mehta on 28/12/26.
//

import Foundation
@testable import RAWGames

final class FakeGamesCache: GamesLocalCache, @unchecked Sendable {
    var games: [Game]?
    private(set) var saveCallCount = 0

    init(games: [Game]? = nil) {
        self.games = games
    }

    func fetchCachedGames() async throws -> [Game]? {
        guard let games, !games.isEmpty else { return nil }
        return games
    }

    func saveGames(_ games: [Game]) async throws {
        saveCallCount += 1
        self.games = games
    }

    func clearAll() async throws {
        games = nil
    }
}
