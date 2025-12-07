//
//  PokemonListResponseDTO.swift
//  Pokedex MVVM
//
//  Created by Anh Lê Việt on 12/5/25.
//
import Foundation

struct PokemonListResponseDTO: Decodable, Sendable {
    let count: Int
    let next: String?
    let previous: String?
    let results: [PokemonListItemDTO]
}

struct PokemonListItemDTO: Decodable, Sendable {
    let name: String
    let url: String
}
