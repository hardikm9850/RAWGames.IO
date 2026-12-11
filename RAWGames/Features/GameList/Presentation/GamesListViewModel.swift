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
}
