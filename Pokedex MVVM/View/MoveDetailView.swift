//
//  MoveDetailView.swift
//  Pokedex MVVM
//
//  Created by Anh Lê Việt on 3/24/26.
//

import SwiftUI

struct MoveDetailView: View {
    @StateObject private var viewModel: MoveDetailViewModel
    @Environment(\.dismiss) var dismiss
    
    init(moveName: String) {
        _viewModel = StateObject(wrappedValue: MoveDetailViewModel(moveName: moveName))
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                if viewModel.isLoading {
                    ProgressView()
                } else if let move = viewModel.move {
                    ScrollView {
                        VStack(spacing: 24) {
                            header(move: move)
                            
                            if let desc = move.description {
                                VStack(alignment: .leading, spacing: 8) {
                                    Text("Effect")
                                        .font(.headline)
                                    Text(desc)
                                        .font(.body)
                                        .foregroundColor(.secondary)
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding()
                                .background(Color.secondary.opacity(0.1))
                                .cornerRadius(16)
                            }
                            
                            statsGrid(move: move)
                            
                            Spacer()
                        }
                        .padding()
                    }
                } else if let error = viewModel.errorMessage {
                    VStack {
                        Image(systemName: "exclamationmark.triangle")
                            .font(.largeTitle)
                            .foregroundColor(.red)
                        Text(error)
                            .multilineTextAlignment(.center)
                            .padding()
                        Button("Retry") {
                            viewModel.load()
                        }
                    }
                }
            }
            .navigationTitle("Move Detail")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
            .onAppear {
                viewModel.load()
            }
        }
    }
    
    private func header(move: PokemonMove) -> some View {
        VStack(spacing: 12) {
            Text(move.name)
                .font(.system(size: 32, weight: .black, design: .rounded))
            
            if let type = move.type {
                let typeObj = PokemonType(rawValue: type.lowercased()) ?? .normal
                Text(type.capitalized)
                    .font(.subheadline.bold())
                    .foregroundColor(.white)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 6)
                    .background(typeObj.color)
                    .clipShape(Capsule())
            }
        }
    }
    
    private func statsGrid(move: PokemonMove) -> some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
            statCard(title: "Power", value: move.power.map { "\($0)" } ?? "---", icon: "bolt.fill", color: .orange)
            statCard(title: "Accuracy", value: move.accuracy.map { "\($0)%" } ?? "---", icon: "scope", color: .blue)
            statCard(title: "Category", value: move.damageClass?.capitalized ?? "---", icon: "swords", color: .purple)
            statCard(title: "Learn", value: "Level Up", icon: "graduationcap.fill", color: .green)
        }
    }
    
    private func statCard(title: String, value: String, icon: String, color: Color) -> some View {
        VStack(spacing: 8) {
            HStack {
                Image(systemName: icon)
                Text(title)
            }
            .font(.caption.bold())
            .foregroundColor(.secondary)
            
            Text(value)
                .font(.title3.bold())
                .foregroundColor(color)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color.secondary.opacity(0.1))
        .cornerRadius(16)
    }
}
