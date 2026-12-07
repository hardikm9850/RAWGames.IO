//
//  FetchGamesUseCase.swift
//  RAWGames
//
//  Created by Hardik Mehta on 01/04/26.
//



internal import Foundation
struct FetchGamesUseCase: Sendable {

    private let repository: GamesRepository

    init(repository: GamesRepository) {
        self.repository = repository
    }

    func execute(page: Int = 1, sort: SortOption) async throws -> [Game] {
        print("step 2:", threadLabel())
        
        let games = try await repository.fetchGames(page: page).filter { !$0.name.isEmpty }
        return games.sorted(by: sort)
    }
    
}

