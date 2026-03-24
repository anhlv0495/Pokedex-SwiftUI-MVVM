//
//  CompareView.swift
//  Pokedex MVVM
//
//  Created by Anh Lê Việt on 3/24/26.
//

import SwiftUI

struct CompareView: View {
    @State private var pokemon1: PokemonDetail?
    @State private var pokemon2: PokemonDetail?
    @State private var isSelecting1 = false
    @State private var isSelecting2 = false
    
    var body: some View {
        ZStack {
            LinearGradient(colors: [.blue.opacity(0.1), .cyan.opacity(0.1)], startPoint: .topLeading, endPoint: .bottomTrailing)
                .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 30) {
                    headerSection
                    
                    HStack(spacing: 20) {
                        selectionCard(pokemon: pokemon1, title: "Pokémon 1") { isSelecting1 = true }
                        Text("VS")
                            .font(.system(.title, design: .rounded))
                            .fontWeight(.black)
                            .foregroundColor(.blue)
                        selectionCard(pokemon: pokemon2, title: "Pokémon 2") { isSelecting2 = true }
                    }
                    .padding(.horizontal)
                    
                    if let p1 = pokemon1, let p2 = pokemon2 {
                        comparisonTable(p1: p1, p2: p2)
                    } else {
                        emptyComparisonState
                    }
                }
                .padding(.vertical)
            }
        }
        .navigationTitle("Comparison Lab")
        .sheet(isPresented: $isSelecting1) {
            PokemonPicker { p in pokemon1 = p }
        }
        .sheet(isPresented: $isSelecting2) {
            PokemonPicker { p in pokemon2 = p }
        }
    }
    
    private var headerSection: some View {
        VStack(spacing: 8) {
            Text("DUAL ANALYZER")
                .font(.caption.bold())
                .foregroundColor(.secondary)
            Text("Side-by-Side Comparison")
                .font(.title2.bold())
        }
    }
    
    private func selectionCard(pokemon: PokemonDetail?, title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            GlassmorphicView {
                VStack {
                    if let p = pokemon {
                        AsyncImage(url: p.imageUrl) { img in
                            img.resizable().scaledToFit()
                        } placeholder: {
                            ProgressView()
                        }
                        .frame(width: 80, height: 80)
                        Text(p.name)
                            .font(.headline)
                            .lineLimit(1)
                    } else {
                        Image(systemName: "plus.circle.fill")
                            .font(.system(size: 40))
                            .foregroundColor(.blue.opacity(0.5))
                        Text(title)
                            .font(.caption.bold())
                    }
                }
                .padding()
            }
        }
        .buttonStyle(.plain)
    }
    
    private func comparisonTable(p1: PokemonDetail, p2: PokemonDetail) -> some View {
        GlassmorphicView {
            VStack(spacing: 16) {
                Text("Stats Breakdown")
                    .font(.headline)
                    .padding(.bottom, 8)
                
                let stats = ["HP", "ATTACK", "DEFENSE", "SP. ATK", "SP. DEF", "SPEED"]
                
                ForEach(0..<min(p1.stats.count, p2.stats.count), id: \.self) { i in
                    let s1 = p1.stats[i]
                    let s2 = p2.stats[i]
                    
                    VStack(spacing: 6) {
                        HStack {
                            Text(s1.name)
                                .font(.caption.bold())
                                .foregroundColor(.secondary)
                            Spacer()
                        }
                        
                        HStack(spacing: 12) {
                            statBar(value: s1.value, total: 150, color: .blue, isLeft: true)
                            
                            VStack {
                                Text("\(s1.value)")
                                    .font(.system(.caption, design: .monospaced))
                                    .bold()
                            }
                            .frame(width: 30)
                            
                            VStack {
                                Text("\(s2.value)")
                                    .font(.system(.caption, design: .monospaced))
                                    .bold()
                            }
                            .frame(width: 30)
                            
                            statBar(value: s2.value, total: 150, color: .orange, isLeft: false)
                        }
                    }
                }
            }
            .padding(20)
        }
        .padding(.horizontal)
    }
    
    private func statBar(value: Int, total: Int, color: Color, isLeft: Bool) -> some View {
        GeometryReader { geo in
            let width = geo.size.width * CGFloat(min(Double(value) / Double(total), 1.0))
            ZStack(alignment: isLeft ? .trailing : .leading) {
                RoundedRectangle(cornerRadius: 4)
                    .fill(color.opacity(0.2))
                RoundedRectangle(cornerRadius: 4)
                    .fill(color)
                    .frame(width: width)
            }
        }
        .frame(height: 8)
    }
    
    private var emptyComparisonState: some View {
        VStack(spacing: 12) {
            Image(systemName: "chart.bar.xaxis")
                .font(.system(size: 40))
                .foregroundColor(.secondary.opacity(0.5))
            Text("Select two Pokémon to begin")
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
        .padding(.top, 40)
    }
}

