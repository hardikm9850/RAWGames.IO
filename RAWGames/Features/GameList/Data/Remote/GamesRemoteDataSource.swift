//
//  GamesRemoteDataSource.swift
//  RAWGames
//
//  Created by Hardik Mehta on 28/12/26.
//

protocol GamesRemoteDataSource: Sendable {
    func fetchGames(page: Int) async throws -> [Game]
    func searchGames(query: String) async throws -> [Game]
}
