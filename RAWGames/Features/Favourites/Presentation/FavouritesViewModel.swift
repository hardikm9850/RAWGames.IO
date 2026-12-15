//
//  FavouritesViewModel.swift
//  RAWGames
//
//  Created by Hardik Mehta on 01/04/26.
//


import Foundation

@Observable
@MainActor
final class FavouritesViewModel {
    
    var favourites: [Game] = []
    var errorMessage: String?
    
    
    // Add these to GamesListViewModel
    //var favouriteIDs: Set<Int> = []
    private let favouritesRepository: FavouritesRepository
    private let apiService: GamesAPIService
    private let favoriteStore: FavouritesStore
    
    // Update init
    init(
        favoriteStore: FavouritesStore,
        apiService: GamesAPIService,
         favouritesRepository: FavouritesRepository) {
             self.favoriteStore = favoriteStore
            self.apiService = apiService
            self.favouritesRepository = favouritesRepository
    }
    
    func toggleFavourite(_ game: Game) async {
        await favoriteStore.toggle(id: game.id)
    }
    
    
    func loadFavourites() async {
        do {
            favourites = try await favouritesRepository.fetchFavourites()
            await favoriteStore.load()
            
        } catch {
            errorMessage = error.localizedDescription
        }
    }
    
    func remove(_ game: Game) async {
        await favoriteStore.remove(id: game.id)
        favourites.removeAll { $0.id == game.id }
    }
    
    func isFavourite(_ id: Int) -> Bool { favoriteStore.isFavourite(id) }
}
