//
//  PokemonCardView.swift
//  Pokedex MVVM
//
//  Created by Anh Lê Việt on 12/5/25.
//

import SwiftUI

struct PokemonCardView: View {
    let pokemon: PokemonListItem
    
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [
                            color(forType: pokemon.mainType).opacity(0.25),
                            Color.white
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .shadow(radius: 4, x: 0, y: 3)
            
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text(pokemon.displayID)
                        .font(.caption2)
                        .fontWeight(.semibold)
                        .foregroundColor(.secondary)
                    Spacer()
                }
                
                HStack {
                    Spacer()
                    AsyncImage(url: pokemon.imageUrl) { phase in
                        switch phase {
                        case .empty:
                            ProgressView()
                                .frame(width: 80, height: 80)
                        case .success(let image):
                            image
                                .resizable()
                                .scaledToFit()
                                .frame(width: 80, height: 80)
                        case .failure:
                            Image(systemName: "questionmark.circle")
                                .resizable()
                                .scaledToFit()
                                .frame(width: 60, height: 60)
                                .foregroundColor(.secondary)
                        @unknown default:
                            EmptyView()
                        }
                    }
                    Spacer()
                }
                .padding(.vertical, 4)
                
                Text(pokemon.displayName)
                    .font(.headline)
                    .lineLimit(1)
                
                if let type = pokemon.mainType {
                    Text(type.capitalized)
                        .font(.caption2)
                        .fontWeight(.semibold)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(color(forType: pokemon.mainType).opacity(0.25))
                        .clipShape(Capsule())
                }
            }
            .padding(10)
        }
        .frame(height: 150)
    }
}

func color(forType type: String?) -> Color {
    guard let type = type?.lowercased() else {
        return Color.gray.opacity(0.3)
    }
    switch type {
    case "grass":    return Color(red: 0.46, green: 0.78, blue: 0.46)
    case "fire":     return Color(red: 0.96, green: 0.56, blue: 0.36)
    case "water":    return Color(red: 0.38, green: 0.62, blue: 0.96)
    case "electric": return Color(red: 0.98, green: 0.86, blue: 0.36)
    case "psychic":  return Color(red: 0.96, green: 0.51, blue: 0.69)
    case "ghost":    return Color(red: 0.53, green: 0.45, blue: 0.78)
    case "fairy":    return Color(red: 0.95, green: 0.72, blue: 0.86)
    default:         return Color.gray.opacity(0.3)
    }
}
