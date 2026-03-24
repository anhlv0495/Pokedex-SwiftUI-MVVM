//
//  TypeSystem.swift
//  Pokedex MVVM
//
//  Created by Anh Lê Việt on 3/24/26.
//

import SwiftUI

enum PokemonType: String, CaseIterable, Identifiable {
    case normal, fire, water, grass, electric, ice, fighting, poison, ground, flying, psychic, bug, rock, ghost, dragon, dark, steel, fairy
    
    var id: String { self.rawValue }
    
    var color: Color {
        switch self {
        case .normal:   return Color(hex: "A8A77A")
        case .fire:     return Color(hex: "EE8130")
        case .water:    return Color(hex: "6390F0")
        case .electric: return Color(hex: "F7D02C")
        case .grass:    return Color(hex: "7AC74C")
        case .ice:      return Color(hex: "96D9D6")
        case .fighting: return Color(hex: "C22E28")
        case .poison:   return Color(hex: "A33EA1")
        case .ground:   return Color(hex: "E2BF65")
        case .flying:   return Color(hex: "A98FF3")
        case .psychic:  return Color(hex: "F95587")
        case .bug:      return Color(hex: "A6B91A")
        case .rock:     return Color(hex: "B6A136")
        case .ghost:    return Color(hex: "735797")
        case .dragon:   return Color(hex: "6F35FC")
        case .dark:     return Color(hex: "705746")
        case .steel:    return Color(hex: "B7B7CE")
        case .fairy:    return Color(hex: "D685AD")
        }
    }
    
    var secondaryColor: Color {
        self.color.opacity(0.7)
    }
    
    var gradient: LinearGradient {
        LinearGradient(
            colors: [color, color.opacity(0.6)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
    
    var meshGradient: some View {
        ZStack {
            color.opacity(0.4)
            Circle()
                .fill(color)
                .frame(width: 200, height: 200)
                .blur(radius: 50)
                .offset(x: -50, y: -50)
            Circle()
                .fill(secondaryColor)
                .frame(width: 150, height: 150)
                .blur(radius: 40)
                .offset(x: 60, y: 60)
        }
    }
}

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 0)
        }

        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}
