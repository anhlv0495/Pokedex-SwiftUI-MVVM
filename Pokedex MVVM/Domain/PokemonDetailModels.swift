//
//  PokemonDetailModels.swift
//  Pokedex MVVM
//
//  Created by Anh Lê Việt on 12/5/25.
//

import Foundation

// Moved to Model/PokemonDetail.swift

struct EvolutionNode: Identifiable, Equatable {
    let id: Int
    let name: String
    let imageUrl: URL?
}

func synchronized<T>(_ lock: Any, closure: () -> T) -> T {
    objc_sync_enter(lock)
    defer { objc_sync_exit(lock) }
    return closure()
}
