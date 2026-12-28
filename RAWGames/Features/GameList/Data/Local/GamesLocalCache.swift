//
//  GamesLocalCache.swift
//  RAWGames
//
//  Created by Hardik Mehta on 28/12/26.
//

protocol GamesLocalCache: Sendable {
    func fetchCachedGames() async throws -> [Game]?
    func saveGames(_ games: [Game]) async throws
    func clearAll() async throws
}
