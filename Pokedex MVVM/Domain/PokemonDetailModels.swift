//
//  PokemonDetailModels.swift
//  Pokedex MVVM
//
//  Created by Anh Lê Việt on 12/5/25.
//

import Foundation

struct PokemonStat: Identifiable, Equatable {
    let id = UUID()
    let name: String
    let value: Int
}

struct PokemonDetail: Equatable {
    let id: Int
    let name: String
    let imageUrl: URL?
    let types: [String]
    let height: Double   // mét
    let weight: Double   // kg
    let stats: [PokemonStat]
    
    let species: String?
    let flavorText: String?
}
