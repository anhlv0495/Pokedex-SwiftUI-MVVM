//
//  MoveDetailViewModel.swift
//  Pokedex MVVM
//
//  Created by Anh Lê Việt on 3/24/26.
//

import Foundation
import Combine

class MoveDetailViewModel: ObservableObject {
    @Published var move: PokemonMove?
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private let repository: PokemonRepositoryProtocol
    private let moveName: String
    
    init(moveName: String, repository: PokemonRepositoryProtocol = PokemonRepository()) {
        self.moveName = moveName
        self.repository = repository
    }
    
    func load() {
        isLoading = true
        errorMessage = nil
        
        repository.getMoveDetail(name: moveName) { [weak self] result in
            DispatchQueue.main.async {
                guard let self = self else { return }
                self.isLoading = false
                switch result {
                case .success(let detail):
                    self.move = detail
                case .failure(let error):
                    self.errorMessage = error.localizedDescription
                }
            }
        }
    }
}
