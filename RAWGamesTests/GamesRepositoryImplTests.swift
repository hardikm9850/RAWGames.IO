//
//  GamesRepositoryImplTests.swift
//  RAWGames
//
//  Created by Hardik Mehta on 28/12/26.
//

import Foundation
import Testing
@testable import RAWGames

@MainActor
struct GamesRepositoryImplTests {

    @Test func emptyRefreshDoesNotWipeCache() async throws {
        let cache = FakeGamesCache(games: [
            makeGame(id: 1, name: "Contra"),
            makeGame(id: 2, name: "GTA")
        ])
        let remote = FakeGamesRemote(games: [])
        let repo = GamesRepositoryImpl(apiService: remote, cacheService: cache)

        await repo.refreshCache(page: 1)

        #expect(cache.games?.map(\.id) == [1, 2])
    }

    @Test func successfulRefreshReplacesCache() async throws {
        let cache = FakeGamesCache(games: [
            makeGame(id: 1, name: "Contra"),
            makeGame(id: 2, name: "GTA")
        ])
        let remote = FakeGamesRemote(games: [makeGame(id: 3, name: "Zelda")])
        let repo = GamesRepositoryImpl(apiService: remote, cacheService: cache)

        #expect(cache.games?.map(\.id) == [1,2])
        
        await repo.refreshCache(page: 1)

        #expect(cache.games?.map(\.id) == [3])
    }

    @Test func failedRefreshKeepsCache() async throws {
        let cache = FakeGamesCache(games: [
            makeGame(id: 1, name: "Contra"),
            makeGame(id: 2, name: "GTA")
        ])
        let remote = FakeGamesRemote()
        remote.errorToThrow = TestError()
        let repo = GamesRepositoryImpl(apiService: remote, cacheService: cache)

        await repo.refreshCache(page: 1)

        #expect(cache.games?.map(\.id) == [1, 2])
        #expect(cache.saveCallCount == 0)
    }
}
