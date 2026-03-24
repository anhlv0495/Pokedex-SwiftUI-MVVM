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
    
    struct MoveEntry: Decodable {
        struct MoveRef: Decodable {
            let name: String
        }
        struct VersionDetail: Decodable {
            struct MethodRef: Decodable {
                let name: String
            }
            let level_learned_at: Int
            let move_learn_method: MethodRef
        }
        let move: MoveRef
        let version_group_details: [VersionDetail]
    }
    
    let id: Int
    let name: String
    let sprites: Sprites
    let types: [TypeEntry]
    let stats: [StatEntry]
    let moves: [MoveEntry]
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
    let evolution_chain: URLReference?
}

struct URLReference: Decodable {
    let url: String
}

struct EvolutionChainDTO: Decodable {
    struct ChainNode: Decodable {
        let species: SpeciesRef
        let evolves_to: [ChainNode]
        
        struct SpeciesRef: Decodable {
            let name: String
            let url: String
        }
    }
    let chain: ChainNode
}

struct MoveDetailDTO: Decodable {
    struct NameRef: Decodable {
        let name: String
    }
    struct EffectEntry: Decodable {
        let effect: String
        let language: NameRef
    }
    
    let id: Int
    let name: String
    let power: Int?
    let accuracy: Int?
    let type: NameRef
    let damage_class: NameRef
    let effect_entries: [EffectEntry]
}

struct LocationEncounterDTO: Decodable {
    struct LocationArea: Decodable {
        let name: String
        let url: String
    }
    struct EncounterDetail: Decodable {
        let chance: Int
        let method: MoveDetailDTO.NameRef
    }
    struct VersionDetail: Decodable {
        let max_chance: Int
        let version: MoveDetailDTO.NameRef
        let encounter_details: [EncounterDetail]
    }
    
    let location_area: LocationArea
    let version_details: [VersionDetail]
}
