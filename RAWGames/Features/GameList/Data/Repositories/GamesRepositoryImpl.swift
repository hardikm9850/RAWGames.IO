//
//  GamesRepositoryImpl.swift
//  RAWGames
//
//  Created by Hardik Mehta on 01/04/26.
//


import Foundation

// actor — coordinates two non-thread-safe resources:
//   1. GamesCacheService  (wraps NSManagedObjectContext)
//   2. GamesAPIService    (stateless struct — but we control request deduplication here)
//
// Being an actor means only one fetch/write can execute at a time.
// No two Tasks can race to simultaneously write stale data over fresh data.
// GamesRepositoryImpl is an actor. It has its own isolation and doesn't run on the main thread.
actor GamesRepositoryImpl: GamesRepository {
    
    private let localDataSource: GamesLocalCache // local
    private let remoteDataSource: GamesRemoteDataSource // remote
    
    
    init(apiService: GamesRemoteDataSource,
         cacheService: GamesLocalCache) {
        self.remoteDataSource = apiService
        self.localDataSource = cacheService
    }
    
    // MARK: - GamesRepository
    
    func fetchGames(page: Int = 1) async throws -> [Game] {

        let cached = try await localDataSource.fetchCachedGames()
        
        if let cached {
            // don't wait for refreshCache to complete. Return the cached data early
            Task { await refreshCache(page: page) }
            return cached
        }
        
        let games = try await remoteDataSource.fetchGames(page: page)
        try await localDataSource.saveGames(games)
        return games
    }
    
    
    func searchGames(query: String) async throws -> [Game] {
        try await remoteDataSource.searchGames(query: query)
    }
    
    func clearCache() async throws {
        try await localDataSource.clearAll()
    }
    
    internal func refreshCache(page: Int) async {
        if let fresh = try? await remoteDataSource.fetchGames(page: page), !fresh.isEmpty {
            try? await localDataSource.saveGames(fresh)
        }
    }
}
