//
//  PokemonDetail.swift
//  Pokedex MVVM
//
//  Created by Anh Lê Việt on 3/24/26.
//

import Foundation

struct PokemonDetail: Identifiable, Equatable {
    let id: Int
    let name: String
    let imageUrl: URL?
    let types: [String]
    let height: Double
    let weight: Double
    let stats: [PokemonStat]
    let species: String?
    let flavorText: String?
    let moves: [PokemonMove]
    let encounters: [PokemonEncounter]
}

struct PokemonEncounter: Identifiable, Equatable {
    let id = UUID()
    let locationName: String
    let chance: Int
    let method: String
    let versions: [String]
}

struct PokemonMove: Identifiable, Equatable {
    let id = UUID()
    let name: String      // Display Name (e.g. "Razor Leaf")
    let apiName: String   // API Slug (e.g. "razor-leaf")
    let learnMethod: String
    let level: Int?
    
    // Detailed info (optional, loaded on demand or if available)
    var power: Int?
    var accuracy: Int?
    var type: String?
    var description: String?
    var damageClass: String?
}

struct PokemonStat: Identifiable, Equatable {
    let id = UUID()
    let name: String
    let value: Int
}
