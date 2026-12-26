//
//  FetchGamesUseCaseTests.swift
//  RAWGamesTests
//
//  Created by Hardik Mehta on 26/12/26.
//

import Foundation
import Testing
@testable import RAWGames

@MainActor
struct FetchGamesUseCaseTests {
    
    @Test func filtersOutGamesWithEmptyName() async throws {
        let repo = FakeGamesRepository(games: [
            makeGame(id: 1, name: ""),
            makeGame(id: 2, name: "Zelda")
        ])
        let useCase = FetchGamesUseCase(repository: repo)

        let result = try await useCase.execute(sort: .name)

        #expect(result.map(\.id) == [2])
    }
    
    @Test func sortsByRatingHighestFirst() async throws {
        let repo = FakeGamesRepository(games: [
            makeGame(id: 1, name: "Payalu", rating: 150),
            makeGame(id: 34, name: "Bob", rating: 30),
            makeGame(id: 2, name: "Zelda", rating: 35),
            makeGame(id: 3, name: "Amar", rating : 33)
        ])
        let useCase = FetchGamesUseCase(repository: repo)
        
        let result = try await useCase.execute(sort: .ratings)
        #expect(result.map(\.name) == ["Payalu", "Zelda", "Amar", "Bob"])
    }
    
    @Test(arguments: [
        (SortOption.name, [2, 1, 3]),
        (SortOption.ratings, [2, 3, 1]),
        (SortOption.releaseDate, [3, 1, 2])
    ])
    func sortsByOption(option: SortOption, expectedIds: [Int]) async throws {
        let repo = FakeGamesRepository(games: [
            makeGame(id: 1, name: "Bob", rating: 3, released: "2020-01-01"),
            makeGame(id: 2, name: "Amar", rating: 5, released: "2018-01-01"),
            makeGame(id: 3, name: "Cleo", rating: 4, released: "2022-01-01")
        ])
        let useCase = FetchGamesUseCase(repository: repo)

        let result = try await useCase.execute(sort: option)

        #expect(result.map(\.id) == expectedIds)
    }
}

struct FakeGamesRepository: GamesRepository {
    func fetchGames(page: Int) async throws -> [RAWGames.Game] {
        return games
    }
    
    func searchGames(query: String) async throws -> [RAWGames.Game] {
        return []
    }
    
    func clearCache() async throws {
        ()
    }
    
    let games: [Game]
    // fetchGames returns games; the other two are stubs
}


func makeGame(id: Int = 1, name: String = "Game", rating: Double = 0, released: String? = nil) -> Game {
    return Game(id: id, name: name, backgroundImage: nil, rating: rating, released: released)
}
