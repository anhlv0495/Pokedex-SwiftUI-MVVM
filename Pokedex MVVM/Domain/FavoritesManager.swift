//
//  FavoritesManager.swift
//  Pokedex MVVM
//
//  Created by Anh Lê Việt on 3/24/26.
//

import Foundation
import Combine

class FavoritesManager: ObservableObject {
    static let shared = FavoritesManager()
    
    @Published var favoriteIDs: Set<Int> = []
    private let key = "com.pokedex.favorites"
    
    private init() {
        load()
    }
    
    func toggleFavorite(id: Int) {
        if favoriteIDs.contains(id) {
            favoriteIDs.remove(id)
        } else {
            favoriteIDs.insert(id)
        }
        save()
    }
    
    func isFavorite(id: Int) -> Bool {
        favoriteIDs.contains(id)
    }
    
    private func save() {
        let array = Array(favoriteIDs)
        UserDefaults.standard.set(array, forKey: key)
    }
    
    private func load() {
        if let array = UserDefaults.standard.array(forKey: key) as? [Int] {
            favoriteIDs = Set(array)
        }
    }
}
