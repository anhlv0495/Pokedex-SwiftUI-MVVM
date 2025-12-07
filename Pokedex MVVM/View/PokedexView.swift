//
//  PokedexView.swift
//  Pokedex MVVM
//
//  Created by Anh Lê Việt on 12/5/25.
//

import SwiftUI

struct PokedexView: View {
    @StateObject private var viewModel = PokedexViewModel()
    
    private let columns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color(.systemGroupedBackground)
                    .ignoresSafeArea()
                
                VStack(spacing: 12) {
                    // Search bar
                    HStack {
                        Image(systemName: "magnifyingglass")
                        TextField("Search Pokémon by name or #id", text: $viewModel.searchText)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled(true)
                    }
                    .padding(10)
                    .background(Color.white)
                    .clipShape(Capsule())
                    .shadow(radius: 2, x: 0, y: 1)
                    .padding(.horizontal)
                    .padding(.top, 8)
                    
                    if viewModel.isLoading && viewModel.pokemons.isEmpty {
                        Spacer()
                        ProgressView("Loading Pokédex…")
                        Spacer()
                    } else if let error = viewModel.errorMessage, viewModel.pokemons.isEmpty {
                        Spacer()
                        VStack(spacing: 8) {
                            Text("Có lỗi xảy ra")
                                .font(.headline)
                            Text(error)
                                .font(.caption)
                                .multilineTextAlignment(.center)
                            Button("Thử lại") {
                                viewModel.loadInitial()
                            }
                            .padding(.top, 8)
                        }
                        .padding()
                        Spacer()
                    } else {
                        ScrollView {
                            LazyVGrid(columns: columns, spacing: 22) {
                                ForEach(viewModel.filteredPokemons) { pokemon in
                                    NavigationLink {
                                        PokemonDetailView(basicInfo: pokemon)
                                    } label: {
                                        PokemonCardView(pokemon: pokemon)
                                    }
                                    .buttonStyle(.plain)
                                    .onAppear {
                                        viewModel.loadMoreIfNeeded(currentItem: pokemon)
                                    }
                                }
                            }
                            .padding(.horizontal)
                            .padding(.top, 4)
                            
                            if viewModel.isLoadingMore {
                                ProgressView("Loading more…")
                                    .padding(.vertical, 16)
                            }
                            
                            if let error = viewModel.errorMessage {
                                Text("Error: \(error)")
                                    .font(.caption)
                                    .foregroundColor(.red)
                                    .padding()
                            }
                        }
                    }
                }
            }
            .navigationTitle("Pokédex")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                        HStack {
                            NavigationLink {
                                QuizView()           // nếu bạn đã làm quiz
                            } label: {
                                Image(systemName: "questionmark.circle")
                            }

                            NavigationLink {
                                FastFindView()       // màn Catch ’em Fast mới
                            } label: {
                                Image(systemName: "bolt.fill")
                            }
                        }
                    }
                        }
        }
        .onAppear {
            if viewModel.pokemons.isEmpty {
                viewModel.loadInitial()
            }
        }
    }
}

// Preview

struct PokedexView_Previews: PreviewProvider {
    static var previews: some View {
        PokedexView()
    }
}
