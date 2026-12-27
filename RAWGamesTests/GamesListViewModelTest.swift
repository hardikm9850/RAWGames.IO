//
//  GamesListViewModelTest.swift
//  RAWGames
//
//  Created by Hardik Mehta on 27/12/26.
//

import Foundation
import Testing
@testable import RAWGames

@MainActor
struct GamesListViewModelTest {

    @Test func loadGamesMarksFavourites() async throws {
        var games = [] as [Game]
        games.append(Game(id: 1, name: "Contra", backgroundImage: nil, rating: 3, released: nil))
        games.append(Game(id: 2, name: "GTA", backgroundImage: nil, rating: 5, released: nil))
        let (viewModel, _, _) = self.makeViewModel(games: games, favouriteIds: [2])
        
        await viewModel.loadGames()
        #expect(viewModel.games.map(\.id) == [2,1])
        #expect(viewModel.games.map(\.isFavorite) == [true, false])
    }
    
    @Test func loadGamesFailureSetsErrorMessage() async throws {
        var games = [] as [Game]
        games.append(Game(id: 1, name: "Contra", backgroundImage: nil, rating: 3, released: nil))
        games.append(Game(id: 2, name: "GTA", backgroundImage: nil, rating: 5, released: nil))
        
        let (viewModel, fakeGameRepo, _) = self.makeViewModel(games: games, favouriteIds: [2])
        fakeGameRepo.errorToThrow = TestError()
        
        await viewModel.loadGames()
        #expect(viewModel.errorMessage != nil)
        #expect(viewModel.games.isEmpty)
        #expect(viewModel.isLoading == false)        
    }
    
    @Test func setSortReordersAndPersists() async throws {
        let games = [
            makeGame(id: 1, name: "Contra", rating: 5),
            makeGame(id: 2, name: "Altered Beast", rating: 3)
        ]
        let defaults = UserDefaults(suiteName: UUID().uuidString)!
        let (viewModel, _, _) = makeViewModel(games: games, defaults: defaults)
        await viewModel.loadGames()
        #expect(viewModel.games.map(\.id) == [1, 2])

        viewModel.setSort(option: .name)

        #expect(viewModel.games.map(\.id) == [2, 1])
        let relaunched = makeViewModel(defaults: defaults).vm
        #expect(relaunched.sortOption == .name)
    }

    @Test func refreshClearsCacheThenLoads() async throws {
        let games = [makeGame(id: 1, name: "Contra", rating: 5)]
        let (viewModel, gamesRepo, _) = makeViewModel(games: games)

        await viewModel.refresh()

        #expect(gamesRepo.clearCacheCallCount == 1)
        #expect(viewModel.games.map(\.id) == [1])
    }

    // ------ Create ------
    private func makeViewModel(
        games: [Game] = [],
        favouriteIds: Set<Int> = [],
        defaults: UserDefaults = UserDefaults(suiteName: UUID().uuidString)!
    ) -> (vm: GamesListViewModel, gamesRepo: FakeGamesRepository, favouritesRepo: FakeFavouritesRepository) {
        let gamesRepo = FakeGamesRepository(games: games)
        let favouritesRepo = FakeFavouritesRepository(favouriteIds: favouriteIds)

        let viewModel = GamesListViewModel(
            favouritesStore: FavouritesStore(repository: favouritesRepo),
            fetchGamesUseCase: FetchGamesUseCase(repository: gamesRepo),
            searchGamesUseCase: SearchGamesUseCase(repository: gamesRepo),
            clearCachedGamesUseCase: ClearCachedGamesUseCase(repository: gamesRepo),
            defaults: defaults
        )
        return (viewModel, gamesRepo, favouritesRepo)
    }
}
