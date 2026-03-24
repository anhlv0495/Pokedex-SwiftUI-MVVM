//
//  TypeMatchupView.swift
//  Pokedex MVVM
//
//  Created by Anh Lê Việt on 3/24/26.
//

import SwiftUI

struct TypeMatchupView: View {
    @State private var selectedTypes: [String] = []
    
    let allTypes = [
        "normal", "fire", "water", "grass", "electric", "ice",
        "fighting", "poison", "ground", "flying", "psychic", "bug",
        "rock", "ghost", "dragon", "dark", "steel", "fairy"
    ]
    
    var body: some View {
        ZStack {
            LinearGradient(colors: [.orange.opacity(0.1), .red.opacity(0.1)], startPoint: .topLeading, endPoint: .bottomTrailing)
                .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 24) {
                    headerSection
                    
                    typeSelectionGrid
                    
                    if !selectedTypes.isEmpty {
                        effectivenessSection
                    }
                }
                .padding()
            }
        }
        .navigationTitle("Matchup Lab")
    }
    
    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("TYPE CALCULATOR")
                .font(.caption.bold())
                .foregroundColor(.secondary)
            Text("Check Vulnerabilities")
                .font(.title2.bold())
            Text("Select up to 2 types to see how they perform defensively.")
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    
    private var typeSelectionGrid: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 100))], spacing: 10) {
            ForEach(allTypes, id: \.self) { type in
                let isSelected = selectedTypes.contains(type)
                let typeObj = PokemonType(rawValue: type) ?? .normal
                
                Button {
                    toggleType(type)
                } label: {
                    Text(type.capitalized)
                        .font(.caption.bold())
                        .foregroundColor(isSelected ? .white : .primary)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(isSelected ? typeObj.color : Color.white.opacity(0.3))
                        .clipShape(Capsule())
                        .overlay(
                            Capsule().stroke(typeObj.color.opacity(0.3), lineWidth: isSelected ? 0 : 1)
                        )
                }
                .buttonStyle(.plain)
            }
        }
    }
    
    private var effectivenessSection: some View {
        VStack(spacing: 20) {
            let weaknesses = TypeMatchupManager.shared.getWeaknesses(for: selectedTypes)
            
            effectivenessGroup(title: "Weak Against (2x/4x)", 
                               items: weaknesses.filter { $0.value > 1.0 }, 
                               color: .red)
            
            effectivenessGroup(title: "Resistant To (0.5x/0.25x)", 
                               items: weaknesses.filter { $0.value < 1.0 && $0.value > 0 }, 
                               color: .green)
            
            effectivenessGroup(title: "Immune To (0x)", 
                               items: weaknesses.filter { $0.value == 0 }, 
                               color: .gray)
        }
    }
    
    private func effectivenessGroup(title: String, items: [String: Double], color: Color) -> some View {
        Group {
            if !items.isEmpty {
                GlassmorphicView {
                    VStack(alignment: .leading, spacing: 12) {
                        Text(title)
                            .font(.headline)
                            .foregroundColor(color)
                        
                        FlowLayout(items: items.keys.sorted()) { type in
                            HStack(spacing: 4) {
                                Text(type.capitalized)
                                let mult = items[type] ?? 1.0
                                Text(String(format: "%.1gx", mult))
                                    .font(.caption2.bold())
                                    .opacity(0.7)
                            }
                            .font(.caption.bold())
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(color.opacity(0.1))
                            .cornerRadius(8)
                        }
                    }
                    .padding(20)
                }
            }
        }
    }
    
    private func toggleType(_ type: String) {
        if selectedTypes.contains(type) {
            selectedTypes.removeAll { $0 == type }
        } else {
            if selectedTypes.count < 2 {
                selectedTypes.append(type)
            } else {
                selectedTypes = [type]
            }
        }
    }
}
