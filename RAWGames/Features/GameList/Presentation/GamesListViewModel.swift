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
    //var favouriteIDs: Set<Int> = []
    var route: Route?
    var hasLoadedInitialGames = false
    
    // MARK: - Dependencies — use cases, not services
    private let fetchGamesUseCase: FetchGamesUseCase
    private let searchGamesUseCase: SearchGamesUseCase
    private let clearCachedGamesUseCase: ClearCachedGamesUseCase
    private static let sortKey = "sortOption"
    private var searchTask: Task<Void, Never>?
    private let favouritesStore: FavouritesStore
    private let defaults: UserDefaults
    var sortOption: SortOption = .ratings
    
    
    init(
        favouritesStore: FavouritesStore,
        fetchGamesUseCase: FetchGamesUseCase,
        searchGamesUseCase: SearchGamesUseCase,
        clearCachedGamesUseCase : ClearCachedGamesUseCase,
        defaults: UserDefaults = .standard
    ) {
        self.favouritesStore = favouritesStore
        self.fetchGamesUseCase = fetchGamesUseCase
        self.searchGamesUseCase = searchGamesUseCase
        self.clearCachedGamesUseCase = clearCachedGamesUseCase
        self.defaults = defaults
        let saved = defaults.string(forKey: Self.sortKey)
        
        if let saved = saved, let option = SortOption(rawValue: saved) {
            sortOption = option
        } else {
            sortOption = .ratings
        }
    }
    
    func loadGames() async {
        
        
        guard !isLoading else { return }
        await favouritesStore.load()
        isLoading = true
        errorMessage = nil
        defer {
            isLoading = false
        }

        do {
            async let games = fetchGamesUseCase.execute(sort: sortOption)
            
            let fetchedGames = try await games
            let favouriteIDs = favouritesStore.ids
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
        await favouritesStore.load()
    }
    
    func toggleFavourite(_ game: Game) async {
        errorMessage = nil
        
        await favouritesStore.toggle(id: game.id)
        updateGameFavouriteState(game.id)
    }
    
    
    private func updateGameFavouriteState(_ gameID: Int) {
        for index in games.indices where games[index].id == gameID {
            games[index].isFavorite = favouritesStore.isFavourite(gameID)
        }
    }
    
    func onGameClicked(_ game: Game) {
        print("viewmodel updates the state")
        route = .detail(game.id)
    }
    
    func setSort(option: SortOption) {
        guard option != sortOption else { return }
        sortOption = option
        defaults.set(option.rawValue, forKey: Self.sortKey)
        games = games.sorted(by: option)
    }
    
    func isFavourite(id: Int) -> Bool {
        favouritesStore.isFavourite(id)
    }
}
