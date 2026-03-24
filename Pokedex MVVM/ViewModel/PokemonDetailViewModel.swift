//
//  PokemonDetailViewModel.swift
//  Pokedex MVVM
//
//  Created by Anh Lê Việt on 12/5/25.
//

import Foundation
import Combine


final class PokemonDetailViewModel: ObservableObject {
    @Published private(set) var detail: PokemonDetail?
    @Published private(set) var evolutionChain: [EvolutionNode] = []
    @Published private(set) var isFavorite: Bool = false
    @Published private(set) var isLoading: Bool = false
    @Published private(set) var errorMessage: String?
    
    private let repository: PokemonRepositoryProtocol
    private let id: Int
    
    init(id: Int,
         repository: PokemonRepositoryProtocol = PokemonRepository()) {
        self.id = id
        self.repository = repository
    }
    
    func load() {
        guard !isLoading else { return }
        isLoading = true
        errorMessage = nil
        
        repository.getPokemonDetail(id: id) { [weak self] result in
            DispatchQueue.main.async {
                guard let self = self else { return }
                self.isLoading = false
                switch result {
                case .success(let detail):
                    self.detail = detail
                    self.isFavorite = FavoritesManager.shared.isFavorite(id: self.id)
                    self.loadEvolutionChain()
                case .failure(let error):
                    self.errorMessage = error.localizedDescription
                }
            }
        }
    }
    
    private func loadEvolutionChain() {
        repository.getEvolutionChain(id: id) { [weak self] result in
            DispatchQueue.main.async {
                guard let self = self else { return }
                if case .success(let chain) = result {
                    self.evolutionChain = chain
                }
            }
        }
    }
    
    func toggleFavorite() {
        FavoritesManager.shared.toggleFavorite(id: id)
        isFavorite = FavoritesManager.shared.isFavorite(id: id)
    }
}
