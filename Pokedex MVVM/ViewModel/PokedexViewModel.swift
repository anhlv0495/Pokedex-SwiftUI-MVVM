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
    @Published var selectedType: PokemonType? = nil
    @Published var sortOption: SortOption = .id
    @Published var onlyShowFavorites: Bool = false
    
    @Published private(set) var isLoading: Bool = false
    @Published private(set) var isLoadingMore: Bool = false
    @Published private(set) var errorMessage: String?
    
    enum SortOption: String, CaseIterable {
        case id = "ID"
        case name = "Name"
    }
    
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
        var result = pokemons
        
        // Filter by text
        let text = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        if !text.isEmpty {
            result = result.filter { item in
                item.name.lowercased().contains(text.lowercased()) ||
                String(format: "%03d", item.id).contains(text)
            }
        }
        
        // Filter by type
        if let selectedType = selectedType {
            result = result.filter { $0.mainType?.lowercased() == selectedType.rawValue.lowercased() }
        }
        
        // Filter by favorites
        if onlyShowFavorites {
            result = result.filter { FavoritesManager.shared.isFavorite(id: $0.id) }
        }
        
        // Sort
        switch sortOption {
        case .id:
            result.sort { $0.id < $1.id }
        case .name:
            result.sort { $0.name < $1.name }
        }
        
        return result
    }
    
    // MARK: - Private
    
    private func setupSearchBinding() {
        $searchText
            .debounce(for: .milliseconds(500), scheduler: RunLoop.main)
            .removeDuplicates()
            .sink { [weak self] text in
                guard let self = self, !text.isEmpty else { return }
                
                // If we don't have a local match, try to fetch it directly
                let localMatch = self.pokemons.first { 
                    $0.name.lowercased().contains(text.lowercased()) || 
                    String($0.id).contains(text)
                }
                
                if localMatch == nil {
                    self.searchForPokemon(query: text)
                }
            }
            .store(in: &cancellables)
    }
    
    private func searchForPokemon(query: String) {
        let normalizedQuery = query.lowercased().trimmingCharacters(in: .whitespaces)
        guard !normalizedQuery.isEmpty else { return }
        
        repository.getPokemonDetail(name: normalizedQuery) { [weak self] result in
            DispatchQueue.main.async {
                guard let self = self else { return }
                if case .success(let detail) = result {
                    let item = PokemonListItem(
                        id: detail.id,
                        name: detail.name,
                        imageUrl: detail.imageUrl,
                        mainType: detail.types.first
                    )
                    if !self.pokemons.contains(where: { $0.id == item.id }) {
                        self.pokemons.append(item)
                    }
                }
            }
        }
    }
}
