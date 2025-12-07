//
//  PokedexViewModel.swift
//  Pokedex MVVM
//
//  Created by Anh Lê Việt on 12/5/25.
//

import Foundation
import Combine

final class PokedexViewModel: ObservableObject {
    // MARK: - Input / Output
    
    @Published private(set) var pokemons: [PokemonListItem] = []
    @Published var searchText: String = ""
    @Published private(set) var isLoading: Bool = false
    @Published private(set) var isLoadingMore: Bool = false
    @Published private(set) var errorMessage: String?
    
    private let repository: PokemonRepositoryProtocol
    
    // phân trang
    private var currentOffset: Int = 0
    private let limit: Int = 20
    private var canLoadMore: Bool = true
    
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - Init
    
    init(repository: PokemonRepositoryProtocol = PokemonRepository()) {
        self.repository = repository
        setupSearchBinding()
    }
    
    // MARK: - Public
    
    func loadInitial() {
        guard !isLoading else { return }
        isLoading = true
        errorMessage = nil
        currentOffset = 0
        canLoadMore = true
        
        repository.getPokemonPage(limit: limit, offset: currentOffset) { [weak self] result in
            DispatchQueue.main.async {
                guard let self = self else { return }
                self.isLoading = false
                switch result {
                case .success(let items):
                    self.pokemons = items
                    self.currentOffset += self.limit
                    self.canLoadMore = !items.isEmpty
                case .failure(let error):
                    self.errorMessage = error.localizedDescription
                }
            }
        }
    }
    
    func loadMoreIfNeeded(currentItem item: PokemonListItem) {
        guard !isLoadingMore,
              canLoadMore,
              errorMessage == nil else { return }
        
        // chỉ load thêm khi scroll đến gần cuối danh sách hiện có
        let thresholdIndex = pokemons.index(pokemons.endIndex, offsetBy: -5, limitedBy: pokemons.startIndex) ?? pokemons.startIndex
        guard let index = pokemons.firstIndex(of: item),
              index >= thresholdIndex else { return }
        
        isLoadingMore = true
        
        repository.getPokemonPage(limit: limit, offset: currentOffset) { [weak self] result in
            DispatchQueue.main.async {
                guard let self = self else { return }
                self.isLoadingMore = false
                switch result {
                case .success(let items):
                    self.pokemons.append(contentsOf: items)
                    self.currentOffset += self.limit
                    self.canLoadMore = !items.isEmpty
                case .failure(let error):
                    self.errorMessage = error.localizedDescription
                }
            }
        }
    }
    
    // filtered list cho View
    var filteredPokemons: [PokemonListItem] {
        let text = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else {
            return pokemons
        }
        return pokemons.filter { item in
            item.name.lowercased().contains(text.lowercased()) ||
            String(format: "%03d", item.id).contains(text)
        }
    }
    
    // MARK: - Private
    
    private func setupSearchBinding() {
        // Có thể debounce searchText nếu muốn gọi API theo tên,
        // hiện tại chỉ filter local nên không bắt buộc
        $searchText
            .removeDuplicates()
            .sink { _ in }
            .store(in: &cancellables)
    }
}
