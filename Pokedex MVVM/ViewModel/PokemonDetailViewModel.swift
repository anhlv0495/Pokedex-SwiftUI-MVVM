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
            Task { @MainActor in
                guard let self else { return }
                self.isLoading = false
                switch result {
                case .success(let detail):
                    self.detail = detail
                case .failure(let error):
                    self.errorMessage = error.localizedDescription
                }
            }
        }
    }
}
