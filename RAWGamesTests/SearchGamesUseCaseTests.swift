//
//  SearchGamesUseCaseTests.swift
//  RAWGames
//
//  Created by Hardik Mehta on 26/12/26.
//

import Testing
@testable import RAWGames

@MainActor
struct SearchGamesUseCaseTests {
    
    @Test func shortQueryThrowsError() async throws {
        
        let repo = FakeGamesRepository(games: [
            makeGame(id: 1, name: ""),
            makeGame(id: 2, name: "Zelda")
        ])
        let useCase = SearchGamesUseCase(repository: repo)
        
        await #expect(throws: UseCaseError.self) {
            try await useCase.execute(query: "a", sort: .name)
        }
    }
    
    @Test func queryGetsTrimmed() async throws {
        
        let repo = FakeGamesRepository(games: [
            makeGame(id: 1, name: "Mario"),
            makeGame(id: 2, name: "Zelda")
        ])
        let useCase = SearchGamesUseCase(repository: repo)
        
        _ = try await useCase.execute(query: "   zelda   ", sort: .name)

        #expect(repo.searchedQueries == ["zelda"])
    }

    @Test func sortsResults() async throws {
        let repo = FakeGamesRepository(games: [
            makeGame(id: 1, name: "Zelda"),
            makeGame(id: 2, name: "Amar")
        ])
        let useCase = SearchGamesUseCase(repository: repo)

        let result = try await useCase.execute(query: "zelda", sort: .name)

        #expect(result.map(\.id) == [2, 1])
    }
}
