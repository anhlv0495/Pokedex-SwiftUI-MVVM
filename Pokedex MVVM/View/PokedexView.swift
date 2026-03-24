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
            VStack(spacing: 0) {
                // Custom Header
                VStack(spacing: 16) {
                    HStack {
                        Text("Pokédex")
                            .font(.system(size: 34, weight: .bold, design: .rounded))
                        Spacer()
                        
                        Menu {
                            ForEach(PokedexViewModel.SortOption.allCases, id: \.self) { option in
                                Button {
                                    viewModel.sortOption = option
                                } label: {
                                    HStack {
                                        Text(option.rawValue)
                                        if viewModel.sortOption == option {
                                            Image(systemName: "checkmark")
                                        }
                                    }
                                }
                            }
                        } label: {
                            Image(systemName: "arrow.up.arrow.down")
                                .font(.title3)
                                .foregroundColor(.primary)
                                .padding(10)
                                .background(Color.white)
                                .clipShape(Circle())
                                .shadow(radius: 2)
                        }
                        
                        Button {
                            HapticManager.shared.impact(style: .light)
                            withAnimation(.spring()) {
                                viewModel.onlyShowFavorites.toggle()
                            }
                        } label: {
                            Image(systemName: viewModel.onlyShowFavorites ? "heart.fill" : "heart")
                                .font(.title3)
                                .foregroundColor(viewModel.onlyShowFavorites ? .red : .primary)
                                .padding(10)
                                .background(Color.white)
                                .clipShape(Circle())
                                .shadow(radius: 2)
                        }
                        
                        Menu {
                            NavigationLink(destination: TeamView()) {
                                Label("Team Builder", systemImage: "person.3.fill")
                            }
                            NavigationLink(destination: TypeMatchupView()) {
                                Label("Matchup Lab", systemImage: "bolt.shield.fill")
                            }
                            NavigationLink(destination: CompareView()) {
                                Label("Comparison Lab", systemImage: "arrow.left.and.right.righttriangle.left.righttriangle.right.fill")
                            }
                        } label: {
                            Image(systemName: "flask.fill")
                                .font(.title3)
                                .foregroundColor(.primary)
                                .padding(10)
                                .background(Color.white)
                                .clipShape(Circle())
                                .shadow(radius: 2)
                        }
                    }
                    .padding(.horizontal)
                    .padding(.top, 8)
                    
                    // Search Bar
                    HStack {
                        Image(systemName: "magnifyingglass")
                            .foregroundColor(.secondary)
                        TextField("Search Pokémon...", text: $viewModel.searchText)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled(true)
                    }
                    .padding(12)
                    .background(Color(.systemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                    .shadow(color: .black.opacity(0.05), radius: 5, x: 0, y: 2)
                    .padding(.horizontal)
                }
                .padding(.bottom, 16)
                .background(Color(.systemGroupedBackground))
                
                // Type Filter Bar
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 10) {
                        Button {
                            viewModel.selectedType = nil
                        } label: {
                            Text("All")
                                .font(.subheadline.bold())
                                .padding(.horizontal, 16)
                                .padding(.vertical, 8)
                                .background(viewModel.selectedType == nil ? Color.primary : Color.white)
                                .foregroundColor(viewModel.selectedType == nil ? Color(.systemBackground) : .primary)
                                .clipShape(Capsule())
                                .shadow(radius: 1)
                        }
                        
                        ForEach(PokemonType.allCases) { type in
                            Button {
                                if viewModel.selectedType == type {
                                    viewModel.selectedType = nil
                                } else {
                                    viewModel.selectedType = type
                                }
                            } label: {
                                Text(type.rawValue.capitalized)
                                    .font(.subheadline.bold())
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 8)
                                    .background(viewModel.selectedType == type ? type.color : Color.white)
                                    .foregroundColor(viewModel.selectedType == type ? .white : .primary)
                                    .clipShape(Capsule())
                                    .shadow(radius: 1)
                            }
                        }
                    }
                    .padding(.horizontal)
                    .padding(.vertical, 8)
                }
                .background(Color(.systemGroupedBackground))
                
                if viewModel.isLoading && viewModel.pokemons.isEmpty {
                    Spacer()
                    ProgressView()
                        .scaleEffect(1.5)
                    Text("Searching for Pokémon...")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .padding(.top)
                    Spacer()
                } else if let error = viewModel.errorMessage, viewModel.pokemons.isEmpty {
                    Spacer()
                    VStack(spacing: 12) {
                        Image(systemName: "exclamationmark.triangle")
                            .font(.largeTitle)
                            .foregroundColor(.orange)
                        Text("Connection Error")
                            .font(.headline)
                        Text(error)
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                        Button("Retry") {
                            viewModel.loadInitial()
                        }
                        .buttonStyle(.borderedProminent)
                        .clipShape(Capsule())
                    }
                    .padding()
                    Spacer()
                } else {
                    ScrollView {
                        LazyVGrid(columns: columns, spacing: 16) {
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
                        .padding()
                        
                        if viewModel.isLoadingMore {
                            ProgressView()
                                .padding(.vertical)
                        }
                    }
                    .refreshable {
                        viewModel.loadInitial()
                    }
                }
            }
            .background(Color(.systemGroupedBackground))
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    HStack(spacing: 12) {
                        NavigationLink(destination: QuizView()) {
                            Image(systemName: "questionmark.circle.fill")
                                .font(.title3)
                        }
                        NavigationLink(destination: FastFindView()) {
                            Image(systemName: "bolt.circle.fill")
                                .font(.title3)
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
