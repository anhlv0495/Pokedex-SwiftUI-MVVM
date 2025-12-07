//
//  PokemonDetailDTOs.swift
//  Pokedex MVVM
//
//  Created by Anh Lê Việt on 12/5/25.
//

import Foundation

// /pokemon/{id or name}
struct PokemonDetailDTO: Decodable {
    struct SpriteOther: Decodable {
        struct OfficialArtwork: Decodable {
            let front_default: String?
        }
        
        let officialArtwork: OfficialArtwork?
        
        enum CodingKeys: String, CodingKey {
            case officialArtwork = "official-artwork"
        }
    }
    
    struct Sprites: Decodable {
        let other: SpriteOther?
    }
    
    struct TypeEntry: Decodable {
        struct TypeRef: Decodable {
            let name: String
        }
        let type: TypeRef
    }
    
    struct StatEntry: Decodable {
        struct StatRef: Decodable {
            let name: String
        }
        let base_stat: Int
        let stat: StatRef
    }
    
    let id: Int
    let name: String
    let sprites: Sprites
    let types: [TypeEntry]
    let stats: [StatEntry]
    let height: Int
    let weight: Int
}

// /pokemon-species/{id or name}
struct PokemonSpeciesDTO: Decodable {
    struct FlavorTextEntry: Decodable {
        struct LanguageRef: Decodable {
            let name: String
        }
        let flavor_text: String
        let language: LanguageRef
    }
    
    struct GenusEntry: Decodable {
        struct LanguageRef: Decodable {
            let name: String
        }
        let genus: String
        let language: LanguageRef
    }
    
    let flavor_text_entries: [FlavorTextEntry]
    let genera: [GenusEntry]
}
