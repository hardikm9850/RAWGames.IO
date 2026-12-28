//
//  FakeGamesRemote.swift
//  RAWGames
//
//  Created by Hardik Mehta on 28/12/26.
//

import Foundation
@testable import RAWGames

final class FakeGamesRemote: GamesRemoteDataSource, @unchecked Sendable {
    var games: [Game]
    var errorToThrow: Error?

    init(games: [Game] = []) {
        self.games = games
    }

    func fetchGames(page: Int) async throws -> [Game] {
        if let errorToThrow { throw errorToThrow }
        return games
    }

    func searchGames(query: String) async throws -> [Game] {
        if let errorToThrow { throw errorToThrow }
        return games
    }
}
