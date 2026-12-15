//
//  DetailViewModel.swift
//  RAWGames
//
//  Created by Hardik Mehta on 09/04/26.
//

import Foundation

@Observable
@MainActor
class DetailViewModel  {
    
    private let fetchGameDetailUseCase: FetchGameDetailUseCase
    var state: ViewState<GameDetail> = .idle
    let gameId : Int
    private var isTogglingFavourite = false
    private var favoriteStore: FavouritesStore
    
    init(
        favoriteStore: FavouritesStore,
        fetchGameDetailUseCase: FetchGameDetailUseCase,
        gameId: Int
    ) {
        self.favoriteStore = favoriteStore
        self.gameId = gameId
        self.fetchGameDetailUseCase = fetchGameDetailUseCase
    }
    
    func loadGameDetail() async {
        state = .loading

        do {
            let gameDetail = try await fetchGameDetailUseCase.execute(id: gameId)
            state = .loaded(gameDetail)
            print("DetailViewModel : received game detail. Updating the state")
        } catch {
            state = .failed("Unable to load game details. Please try again.")
            print("Error while retrieving game details for id \(gameId): \(error.localizedDescription)")
        }
    }

    func retryLoadGameDetail() {
        Task {
            await loadGameDetail()
        }
    }
    
    func onFavouriteTapped() {
        guard !isTogglingFavourite else { return } // prevent double tap
        
        Task {
            await toggleFavourite()
        }
    }
    
    private func toggleFavourite() async {
        
        guard !isTogglingFavourite, case let .loaded(current) = state else { return }
        
        isTogglingFavourite = true
        defer { isTogglingFavourite = false }
        
        await favoriteStore.toggle(id: current.id)
        let newValue = favoriteStore.isFavourite(current.id)
        
        state = .loaded(current.copy(isFavourite: newValue))
    }
}
