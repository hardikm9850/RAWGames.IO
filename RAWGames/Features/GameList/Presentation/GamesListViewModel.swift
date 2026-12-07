//
//  runs.swift
//  RAWGames
//
//  Created by Hardik Mehta on 31/03/26.
//


import Foundation

@Observable
@MainActor
final class GamesListViewModel {
    
    
    var games: [Game] = []
    var isLoading = false
    var errorMessage: String?
    var searchQuery = ""
    var isSearching = false
    var favouriteIDs: Set<Int> = []
    var route: Route?
    var hasLoadedInitialGames = false
    
    // MARK: - Dependencies — use cases, not services
    private let fetchGamesUseCase: FetchGamesUseCase
    private let searchGamesUseCase: SearchGamesUseCase
    private let updateFavouriteGameUseCase: UpdateFavouriteGameUseCase
    private let fetchFavouritesUseCase: FetchFavouritesUseCase
    private let clearCachedGamesUseCase: ClearCachedGamesUseCase
    private static let sortKey = "sortOption"
    private var searchTask: Task<Void, Never>?
    
    var sortOption: SortOption = .ratings
    
    
    init(fetchGamesUseCase: FetchGamesUseCase,
         searchGamesUseCase: SearchGamesUseCase,
         updateFavouriteGameUseCase: UpdateFavouriteGameUseCase,
         fetchFavouritesUseCase: FetchFavouritesUseCase,
         clearCachedGamesUseCase : ClearCachedGamesUseCase
    ) {
        
        self.fetchGamesUseCase = fetchGamesUseCase
        self.searchGamesUseCase = searchGamesUseCase
        self.updateFavouriteGameUseCase = updateFavouriteGameUseCase
        self.fetchFavouritesUseCase = fetchFavouritesUseCase
        self.clearCachedGamesUseCase = clearCachedGamesUseCase
        let saved = UserDefaults.standard.string(forKey: Self.sortKey)
        
        if let saved = saved, let option = SortOption(rawValue: saved) {
            sortOption = option
        } else {
            sortOption = .ratings
        }
    }
    
    func loadGames() async {
        
        
        guard !isLoading else { return }

        isLoading = true
        errorMessage = nil
        defer {
            isLoading = false
        }

        do {
            async let games = fetchGamesUseCase.execute(sort: sortOption)
            async let favourites = fetchFavouritesUseCase.execute()
            
            let (fetchedGames, fetchedFavourites) = try await (games, favourites)
            print("step 1:", threadLabel())
            
            self.favouriteIDs = Set(
                fetchedFavourites.map { fav in
                    fav.id
                }
            )
            
            self.games = fetchedGames.map { game in
                var updatedGame = game
                updatedGame.isFavorite = favouriteIDs.contains(game.id)
                return updatedGame
            }
            hasLoadedInitialGames = true
        }
        catch {
            errorMessage = error.localizedDescription
            
            print("error occurred while retrieving games \(errorMessage ?? "no error")")
        }
        
    }
    
    func searchQueryChanged() {
        let previous = searchTask
        previous?.cancel()

        let trimmed = searchQuery.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmed.isEmpty || trimmed.count >= 2 else {
            searchTask = nil
            return
        }

        searchTask = Task {
            await previous?.value
            guard !Task.isCancelled else { return }

            if trimmed.isEmpty {
                await loadGames()
                return
            }

            do {
                try await Task.sleep(for: .milliseconds(300))
                await search()
            } catch {}
        }
        
        
    }

    func search() async {
        print("search fired:", searchQuery)
        errorMessage = nil
        isSearching = true
        isLoading = true
        defer {
            isLoading = false
            isSearching = false
        }

        do {
            let results = try await searchGamesUseCase.execute(query: searchQuery, sort: sortOption)
            try Task.checkCancellation()
            games = results
        } catch is CancellationError {
        } catch let error as URLError where error.code == .cancelled {
        } catch {
            errorMessage = error.localizedDescription
        }
    }
    
    func refresh() async {
        try? await clearCachedGamesUseCase.execute()
        await loadGames()
    }
    
    // MARK: - Favourites
    func loadFavouriteIDs() async {
        do {
            favouriteIDs = Set(try await fetchFavouritesUseCase.execute().map(\.id))
        } catch {
            errorMessage = error.localizedDescription
        }
    }
    
    func toggleFavourite(_ game: Game) async {
        errorMessage = nil
        
        do {
            let isFavourite = try await updateFavouriteGameUseCase.execute(id: game.id)
            
            if isFavourite {
                favouriteIDs.insert(game.id)
            } else {
                favouriteIDs.remove(game.id)
            }
        } catch {
            errorMessage = error.localizedDescription
        }
        updateGameFavouriteState(game.id)
    }
    
    private func updateGameFavouriteState(_ gameID: Int) {
        games = games.map { game in
            var updatedGame = game
            updatedGame.isFavorite = favouriteIDs.contains(game.id)
            return updatedGame
        }
    }
    
    func onGameClicked(_ game: Game) {
        print("viewmodel updates the state")
        route = .detail(game.id)
    }
    
    func setSort(option: SortOption) {
        guard option != sortOption else { return }
        sortOption = option
        UserDefaults.standard.set(option.rawValue, forKey: Self.sortKey)
        games = games.sorted(by: option)
    }

    private func slowCall(_ name: String) async -> String {
        try? await Task.sleep(for: .seconds(1))
        return name
    }

    func timingExperiment() async {
        let clock = ContinuousClock()

        let sequential = await clock.measure {
            _ = await slowCall("A")
            _ = await slowCall("B")
        }
        print("sequential:", sequential)

        let concurrent = await clock.measure {
            async let a = slowCall("A")
            async let b = slowCall("B")
            _ = await (a, b)
        }
        print("concurrent:", concurrent)
    }

    private func delayedCall(id: Int) async -> Int {
        try? await Task.sleep(for: .milliseconds((6 - id) * 300))
        return id
    }

    func taskGroupExperiment() async {
        let ids = [1, 2, 3, 4, 5]
        let clock = ContinuousClock()

        let sequentialTime = await clock.measure {
            for id in ids {
                _ = await delayedCall(id: id)
            }
        }
        print("sequential:", sequentialTime)

        var completionOrder: [Int] = []
        let groupTime = await clock.measure {
            await withTaskGroup(of: Int.self) { group in
                for id in ids {
                    group.addTask { await self.delayedCall(id: id) }
                }
                for await id in group {
                    completionOrder.append(id)
                }
            }
        }
        print("group:", groupTime, "order:", completionOrder)
    }

    func cancellationExperiment() async {
        let task = Task {
            print("task: started")
            try? await Task.sleep(for: .seconds(5))
            print("task: finished")
        }
        print("going to sleep")
        try? await Task.sleep(for: .seconds(1))
        print("main: cancelling")
        task.cancel()
        await task.value
        print("main: done, task.isCancelled =", task.isCancelled)
    }
}
