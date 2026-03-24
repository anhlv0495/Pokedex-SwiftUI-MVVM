//
//  TeamView.swift
//  Pokedex MVVM
//
//  Created by Anh Lê Việt on 3/24/26.
//

import SwiftUI

struct TeamView: View {
    @StateObject private var teamManager = TeamManager.shared
    @State private var teamDetails: [PokemonDetail] = []
    @State private var isLoading = false
    @State private var isSelecting = false
    
    private let repository = PokemonRepository()
    
    var body: some View {
        ZStack {
            // Background mesh
            LinearGradient(colors: [.blue.opacity(0.1), .purple.opacity(0.1)], startPoint: .topLeading, endPoint: .bottomTrailing)
                .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 24) {
                    headerSection
                    
                    if isLoading {
                        ProgressView()
                            .padding(.top, 40)
                    } else if teamDetails.isEmpty {
                        emptyState
                    } else {
                        teamGrid
                        analysisSection
                    }
                }
                .padding()
            }
        }
        .navigationTitle("Your Team")
        .sheet(isPresented: $isSelecting) {
            PokemonPicker { pokemon in
                _ = teamManager.addToTeam(id: pokemon.id)
                loadTeamDetails()
            }
        }
        .onAppear {
            loadTeamDetails()
        }
    }
    
    private var headerSection: some View {
        HStack {
            VStack(alignment: .leading) {
                Text("BATTLE CREW")
                    .font(.caption.bold())
                    .foregroundColor(.secondary)
                Text("Squad Management")
                    .font(.title2.bold())
            }
            Spacer()
            // Display team count (X/6)
            Text("\(teamDetails.count)/6")
                .font(.headline)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(Color.blue.opacity(0.1))
                .clipShape(Capsule())
        }
    }
    
    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "person.3.fill")
                .font(.system(size: 64))
                .foregroundColor(.secondary.opacity(0.5))
            Text("No teammates yet")
                .font(.headline)
            Text("Add Pokémon to your team from their detail screens to build a winning combination.")
                .font(.subheadline)
                .multilineTextAlignment(.center)
                .foregroundColor(.secondary)
                .padding(.horizontal, 40)
        }
        .padding(.top, 60)
    }
    
    private var teamGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
            ForEach(teamDetails, id: \.id) { pokemon in
                TeamMemberCard(pokemon: pokemon) {
                    removeFromTeam(id: pokemon.id)
                }
            }
            
            // Empty slots
            ForEach(0..<(6 - teamDetails.count), id: \.self) { _ in
                Button {
                    isSelecting = true
                } label: {
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(Color.secondary.opacity(0.2), style: StrokeStyle(lineWidth: 2, dash: [8]))
                        .frame(height: 120)
                        .overlay(
                            Image(systemName: "plus")
                                .foregroundColor(.secondary.opacity(0.3))
                        )
                }
                .buttonStyle(.plain)
            }
        }
    }
    
    private var analysisSection: some View {
        GlassmorphicView {
            VStack(alignment: .leading, spacing: 16) {
                Text("Type Coverage Analysis")
                    .font(.headline)
                
                let coverage = calculateCoverage()
                
                VStack(alignment: .leading, spacing: 12) {
                    Text("Strong Against")
                        .font(.caption.bold())
                        .foregroundColor(.green)
                    
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 80))], alignment: .leading, spacing: 8) {
                        ForEach(coverage.strengths, id: \.self) { type in
                            Text(type.capitalized)
                                .font(.caption2.bold())
                                .padding(.horizontal, 8)
                                .padding(.vertical, 6)
                                .frame(maxWidth: .infinity)
                                .background(Color.green.opacity(0.1))
                                .cornerRadius(8)
                        }
                    }
                }
                
                VStack(alignment: .leading, spacing: 12) {
                    Text("Weak Against")
                        .font(.caption.bold())
                        .foregroundColor(.red)
                    
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 80))], alignment: .leading, spacing: 8) {
                        ForEach(coverage.weaknesses, id: \.self) { type in
                            Text(type.capitalized)
                                .font(.caption2.bold())
                                .padding(.horizontal, 8)
                                .padding(.vertical, 6)
                                .frame(maxWidth: .infinity)
                                .background(Color.red.opacity(0.1))
                                .cornerRadius(8)
                        }
                    }
                }
            }
            .padding(20)
        }
    }
    
    // MARK: - Logic
    
    private func loadTeamDetails() {
        isLoading = true
        let ids = teamManager.teamIDs
        let group = DispatchGroup()
        var loaded: [PokemonDetail] = []
        
        for id in ids {
            group.enter()
            repository.getPokemonDetail(id: id) { result in
                if case .success(let detail) = result {
                    synchronized(self) {
                        loaded.append(detail)
                    }
                }
                group.leave()
            }
        }
        
        group.notify(queue: .main) {
            isLoading = false
            self.teamDetails = loaded.sorted { d1, d2 in
                ids.firstIndex(of: d1.id) ?? 0 < ids.firstIndex(of: d2.id) ?? 0
            }
        }
    }
    
    private func removeFromTeam(id: Int) {
        teamManager.removeFromTeam(id: id)
        withAnimation {
            teamDetails.removeAll { $0.id == id }
        }
    }
    
    private func calculateCoverage() -> (strengths: [String], weaknesses: [String]) {
        var allWeaknesses: [String: Double] = [:]
        
        for pokemon in teamDetails {
            let weaknesses = TypeMatchupManager.shared.getWeaknesses(for: pokemon.types)
            for (type, multiplier) in weaknesses {
                allWeaknesses[type, default: 1.0] *= multiplier
            }
        }
        
        let strengths = allWeaknesses.filter { $0.value < 1.0 }.map { $0.key }.sorted()
        let weaknesses = allWeaknesses.filter { $0.value > 1.0 }.map { $0.key }.sorted()
        
        return (strengths: strengths, weaknesses: weaknesses)
    }
}

struct TeamMemberCard: View {
    let pokemon: PokemonDetail
    let onRemove: () -> Void
    
    var body: some View {
        GlassmorphicView {
            VStack {
                HStack {
                    Spacer()
                    Button(action: onRemove) {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(.red.opacity(0.7))
                    }
                }
                .padding(.top, 8)
                .padding(.trailing, 8)
                
                AsyncImage(url: pokemon.imageUrl) { img in
                    img.resizable().scaledToFit()
                } placeholder: {
                    ProgressView()
                }
                .frame(width: 60, height: 60)
                
                Text(pokemon.name)
                    .font(.caption.bold())
                    .lineLimit(1)
                
                HStack(spacing: 4) {
                    ForEach(pokemon.types.prefix(2), id: \.self) { type in
                        let color = PokemonType(rawValue: type.lowercased())?.color ?? .gray
                        Circle()
                            .fill(color)
                            .frame(width: 8, height: 8)
                    }
                }
                .padding(.bottom, 12)
            }
        }
        .frame(height: 140)
    }
}

// Simple FlowLayout helper for analysis badges
struct FlowLayout<T: Hashable, V: View>: View {
    let items: [T]
    let viewBuilder: (T) -> V
    
    var body: some View {
        HStack(spacing: 8) {
            ForEach(items, id: \.self) { item in
                viewBuilder(item)
            }
        }
    }
}
