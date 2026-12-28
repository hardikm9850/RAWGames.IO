//
//  SampleData.swift
//  RAWGames
//

#if DEBUG
import Foundation

enum MockAPI {
    static var isEnabled: Bool {
        ProcessInfo.processInfo.arguments.contains("-useMockAPI")
    }
}

enum SampleData {

    static let games: [GameDTO] = [
        GameDTO(id: 3498, name: "Grand Theft Auto V", background_image: nil, rating: 4.47, released: "2013-09-17", genres: [GenreDTO(id: 4, name: "Action")]),
        GameDTO(id: 3328, name: "The Witcher 3: Wild Hunt", background_image: nil, rating: 4.66, released: "2015-05-18", genres: [GenreDTO(id: 5, name: "RPG")]),
        GameDTO(id: 4200, name: "Portal 2", background_image: nil, rating: 4.61, released: "2011-04-18", genres: [GenreDTO(id: 7, name: "Puzzle")]),
        GameDTO(id: 5286, name: "Tomb Raider", background_image: nil, rating: 4.05, released: "2013-03-05", genres: [GenreDTO(id: 4, name: "Action")]),
        GameDTO(id: 13536, name: "Portal", background_image: nil, rating: 4.51, released: "2007-10-09", genres: [GenreDTO(id: 7, name: "Puzzle")]),
        GameDTO(id: 12020, name: "Left 4 Dead 2", background_image: nil, rating: 4.09, released: "2009-11-17", genres: [GenreDTO(id: 2, name: "Shooter")]),
        GameDTO(id: 802, name: "Borderlands 2", background_image: nil, rating: 4.0, released: "2012-09-18", genres: [GenreDTO(id: 2, name: "Shooter")]),
        GameDTO(id: 1030, name: "Limbo", background_image: nil, rating: 4.15, released: "2010-07-21", genres: [GenreDTO(id: 83, name: "Platformer")]),
        GameDTO(id: 28, name: "Red Dead Redemption 2", background_image: nil, rating: 4.59, released: "2018-10-26", genres: [GenreDTO(id: 4, name: "Action")]),
        GameDTO(id: 58175, name: "God of War", background_image: nil, rating: 4.56, released: "2018-04-20", genres: [GenreDTO(id: 4, name: "Action")])
    ]

    static func detail(id: Int) -> GameDetailDTO {
        let game = games.first { $0.id == id } ?? games[0]
        return GameDetailDTO(
            id: game.id,
            name: game.name,
            description_raw: "Sample description for \(game.name). This text comes from SampleData and is shown only when the -useMockAPI launch argument is set.",
            background_image: game.background_image,
            rating: game.rating,
            metacritic: 90,
            released: game.released,
            website: "https://example.com",
            playtime: 25,
            genres: game.genres ?? [],
            platforms: [
                PlatformWrapperDTO(platform: PlatformDTO(name: "PC")),
                PlatformWrapperDTO(platform: PlatformDTO(name: "PlayStation 5"))
            ],
            developers: [NameDTO(name: "Sample Studio")],
            publishers: [NameDTO(name: "Sample Publisher")]
        )
    }

    static func search(query: String) -> [GameDTO] {
        games.filter { $0.name.localizedCaseInsensitiveContains(query) }
    }
}
#endif
