//
//  UpdateFavouriteGameUseCaseTests.swift
//  RAWGamesTests
//
//  Created by Hardik Mehta on 26/12/26.
//

import Foundation
import Testing
@testable import RAWGames

struct TestError: Error {}

@MainActor
struct UpdateFavouriteGameUseCaseTests {

    @Test func togglingNonFavouriteReturnsTrue() async throws {
        let repo = FakeFavouritesRepository()
        let useCase = UpdateFavouriteGameUseCase(repository: repo)

        let result = try await useCase.execute(id: 7)

        #expect(result == true)
        #expect(repo.toggledIds == [7])
    }

    @Test func togglingFavouriteReturnsFalse() async throws {
        let repo = FakeFavouritesRepository(favouriteIds: [7])
        let useCase = UpdateFavouriteGameUseCase(repository: repo)

        let result = try await useCase.execute(id: 7)

        #expect(result == false)
        #expect(repo.favouriteIds.isEmpty)
    }

    @Test func repositoryErrorPropagates() async throws {
        let repo = FakeFavouritesRepository()
        repo.errorToThrow = TestError()
        let useCase = UpdateFavouriteGameUseCase(repository: repo)

        await #expect(throws: TestError.self) {
            try await useCase.execute(id: 7)
        }
    }
}
