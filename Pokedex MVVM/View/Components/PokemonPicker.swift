//
//  PokemonPicker.swift
//  Pokedex MVVM
//
//  Created by Anh Lê Việt on 3/24/26.
//

import SwiftUI

struct PokemonPicker: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var viewModel = PokedexViewModel()
    let onSelect: (PokemonDetail) -> Void
    
    private let repository = PokemonRepository()
    
    var body: some View {
        NavigationStack {
            List {
                ForEach(viewModel.filteredPokemons) { pokemon in
                    Button {
                        repository.getPokemonDetail(id: pokemon.id) { result in
                            if case .success(let detail) = result {
                                onSelect(detail)
                                dismiss()
                            }
                        }
                    } label: {
                        HStack {
                            AsyncImage(url: pokemon.imageUrl) { img in 
                                img.resizable() 
                                    .scaledToFit()
                            } placeholder: { 
                                ProgressView() 
                            }
                            .frame(width: 40, height: 40)
                            
                            VStack(alignment: .leading) {
                                Text(pokemon.displayName)
                                    .font(.headline)
                                if let type = pokemon.mainType {
                                    Text(type.capitalized)
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                            }
                            Spacer()
                        }
                    }
                    .onAppear {
                        viewModel.loadMoreIfNeeded(currentItem: pokemon)
                    }
                }
                
                if viewModel.isLoadingMore {
                    HStack {
                        Spacer()
                        ProgressView()
                        Spacer()
                    }
                    .padding()
                }
            }
            .navigationTitle("Select Pokémon")
            .searchable(text: $viewModel.searchText, prompt: "Search by name or ID")
            .onAppear { 
                if viewModel.pokemons.isEmpty {
                    viewModel.loadInitial() 
                }
            }
        }
    }
}
