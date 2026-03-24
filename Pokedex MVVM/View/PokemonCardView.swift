//
//  PokemonCardView.swift
//  Pokedex MVVM
//
//  Created by Anh Lê Việt on 12/5/25.
//

import SwiftUI

struct PokemonCardView: View {
    let pokemon: PokemonListItem
    
    private var pokemonType: PokemonType {
        PokemonType(rawValue: pokemon.mainType?.lowercased() ?? "normal") ?? .normal
    }
    
    var body: some View {
        ZStack {
            // Background Gradient
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [
                            pokemonType.color.opacity(0.8),
                            pokemonType.color.opacity(0.4)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            
            // Decorative PokeBall
            Image(systemName: "circle.circle")
                .resizable()
                .scaledToFit()
                .frame(width: 120, height: 120)
                .foregroundColor(.white.opacity(0.15))
                .offset(x: 40, y: 30)
                .rotationEffect(.degrees(-15))
            
            VStack(alignment: .leading, spacing: 6) {
                Text(pokemon.displayID)
                    .font(.system(.caption, design: .monospaced))
                    .fontWeight(.bold)
                    .foregroundColor(.white.opacity(0.8))
                
                Text(pokemon.displayName)
                    .font(.title2)
                    .fontWeight(.black)
                    .foregroundColor(.white)
                    .lineLimit(1)
                
                TypeBadge(type: pokemonType)
                
                Spacer()
            }
            .padding(20)
            
            // Image in bottom right
            VStack {
                Spacer()
                HStack {
                    Spacer()
                    AsyncImage(url: pokemon.imageUrl) { phase in
                        if let image = phase.image {
                            image
                                .resizable()
                                .scaledToFit()
                                .frame(width: 110, height: 110)
                                .shadow(color: .black.opacity(0.2), radius: 5, x: 0, y: 5)
                        } else {
                            ProgressView()
                                .frame(width: 110, height: 110)
                        }
                    }
                    .offset(x: 10, y: 10)
                }
            }
            
            // Favorites heart
            VStack {
                HStack {
                    Spacer()
                    if FavoritesManager.shared.isFavorite(id: pokemon.id) {
                        Image(systemName: "heart.fill")
                            .foregroundColor(.white.opacity(0.9))
                            .font(.system(size: 14))
                            .padding(8)
                            .background(Color.white.opacity(0.2))
                            .clipShape(Circle())
                    }
                }
                Spacer()
            }
            .padding(12)
        }
        .frame(height: 180)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .shadow(color: pokemonType.color.opacity(0.3), radius: 10, x: 0, y: 8)
    }
}

struct TypeBadge: View {
    let type: PokemonType
    
    var body: some View {
        Text(type.rawValue.capitalized)
            .font(.caption2)
            .fontWeight(.bold)
            .foregroundColor(.white)
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background(Color.white.opacity(0.25))
            .clipShape(Capsule())
    }
}

#Preview {
    PokemonCardView(pokemon: PokemonListItem(
        id: 1,
        name: "Bulbasaur",
        imageUrl: URL(string: "https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/1.png"),
        mainType: "grass"
    ))
    .padding()
}
