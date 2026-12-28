//
//  FakeGamesRepository.swift
//  RAWGames
//
//  Created by Hardik Mehta on 26/12/26.
//
import Foundation
@testable import RAWGames

class FakeGamesRepository: GamesRepository,  @unchecked Sendable {
    let games: [Game]
    private(set) var searchedQueries: [String] = []
    var errorToThrow: Error?
    private(set) var clearCacheCallCount = 0
    
    init(games: [Game] = []) { self.games = games }
    
    func fetchGames(page: Int) async throws -> [RAWGames.Game] {
        if let errorToThrow { throw errorToThrow }
        return games
    }
    
    func searchGames(query: String) async throws -> [RAWGames.Game] {
        searchedQueries.append(query)
        return games
    }
    
    func clearCache() async throws {
        clearCacheCallCount += 1
    }
    
    
}


func makeGame(id: Int = 1, name: String = "Game", rating: Double = 0, released: String? = nil) -> Game {
    return Game(id: id, name: name, backgroundImage: nil, rating: rating, released: released)
}
