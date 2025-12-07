//
//  PokemonListItem.swift
//  Pokedex MVVM
//
//  Created by Anh Lê Việt on 12/5/25.
//

import Foundation

struct PokemonListItem: Identifiable, Equatable {
    let id: Int
    let name: String
    let imageUrl: URL?
    let mainType: String?    // tạm để nil, sẽ dùng cho detail sau

    var displayID: String {
        String(format: "#%03d", id)
    }

    var displayName: String {
        name.capitalized
    }
}
