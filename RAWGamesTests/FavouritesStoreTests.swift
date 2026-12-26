//
//  FavouritesStoreTests.swift
//  RAWGamesTests
//
//  Created by Hardik Mehta on 26/12/26.
//

import Foundation
import Testing
@testable import RAWGames

@MainActor
struct FavouritesStoreTests {

    @Test func loadFillsIdsFromRepository() async throws {
        let repo = FakeFavouritesRepository(favouriteIds: [1, 3])
        let store = FavouritesStore(repository: repo)

        await store.load()

        #expect(store.ids == [1, 3])
    }

    @Test func reloadReplacesIdsInsteadOfMerging() async throws {
        let repo = FakeFavouritesRepository(favouriteIds: [1, 2])
        let store = FavouritesStore(repository: repo)
        await store.load()
        repo.favouriteIds = [2]

        await store.load()

        #expect(store.ids == [2])
    }

    @Test func toggleAddsNonFavourite() async throws {
        let repo = FakeFavouritesRepository()
        let store = FavouritesStore(repository: repo)

        await store.toggle(id: 7)

        #expect(store.isFavourite(7) == true)
    }

    @Test func toggleRemovesExistingFavourite() async throws {
        let repo = FakeFavouritesRepository(favouriteIds: [7])
        let store = FavouritesStore(repository: repo)
        await store.load()

        await store.toggle(id: 7)

        #expect(store.isFavourite(7) == false)
    }

    @Test func removeDeletesOnlyThatId() async throws {
        let repo = FakeFavouritesRepository(favouriteIds: [1, 2])
        let store = FavouritesStore(repository: repo)
        await store.load()

        await store.remove(id: 1)

        #expect(store.ids == [2])
    }

    @Test func toggleFailureLeavesIdsUnchanged() async throws {
        let repo = FakeFavouritesRepository()
        repo.errorToThrow = TestError()
        let store = FavouritesStore(repository: repo)

        await store.toggle(id: 7)

        #expect(store.ids.isEmpty)
    }

    @Test func loadFailureLeavesIdsUnchanged() async throws {
        let repo = FakeFavouritesRepository(favouriteIds: [1])
        let store = FavouritesStore(repository: repo)
        await store.load()
        repo.errorToThrow = TestError()

        await store.load()

        #expect(store.ids == [1])
    }
}
