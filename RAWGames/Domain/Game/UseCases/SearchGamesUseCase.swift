//
//  SearchGamesUseCase.swift
//  RAWGames
//
//  Created by Hardik Mehta on 03/04/26.
//


internal import Foundation

struct SearchGamesUseCase: Sendable {

    private let repository: GamesRepository

    init(repository: GamesRepository) {
        self.repository = repository
    }

    func execute(query: String, sort: SortOption) async throws -> [Game] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmed.count >= 2 else {
            throw UseCaseError.queryTooShort
        }
        let games = try await repository.searchGames(query: trimmed)
        return games.sorted(by: sort)
    }
}
