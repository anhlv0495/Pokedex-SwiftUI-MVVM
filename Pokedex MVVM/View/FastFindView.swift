//
//  FastFindView.swift
//  Pokedex MVVM
//
//  Created by Anh Lê Việt on 12/5/25.
//

import SwiftUI
import Combine

struct FastFindView: View {
    @StateObject private var viewModel = FastFindViewModel()
    
    // Timer 1 giây
    private let timer = Timer
        .publish(every: 1, on: .main, in: .common)
        .autoconnect()
    
    // Grid 3 cột
    private let columns = [
        GridItem(.flexible(), spacing: 8),
        GridItem(.flexible(), spacing: 8),
        GridItem(.flexible(), spacing: 8)
    ]
    
    private var gameBackground: some View {
        ZStack {
            Color(.systemGroupedBackground).ignoresSafeArea()
            Circle()
                .fill(Color.blue.opacity(0.15))
                .frame(width: 300, height: 300)
                .blur(radius: 60)
                .offset(x: -100, y: -200)
            Circle()
                .fill(Color.purple.opacity(0.1))
                .frame(width: 250, height: 250)
                .blur(radius: 50)
                .offset(x: 150, y: 300)
        }
    }
    
    var body: some View {
        ZStack {
            gameBackground
            
            if viewModel.isLoading {
                ProgressView()
                    .scaleEffect(1.5)
            } else if viewModel.isGameOver {
                gameOverView
            } else if let question = viewModel.currentQuestion {
                mainGameView(question)
            }
        }
        .navigationTitle("Catch ’em Fast")
        .onAppear { viewModel.startGame() }
        .onReceive(timer) { _ in viewModel.tick() }
    }
    
    private func mainGameView(_ question: FastFindQuestion) -> some View {
        VStack(spacing: 24) {
            headerView(target: question.target)
                .padding(.horizontal)
            
            LazyVGrid(columns: columns, spacing: 12) {
                ForEach(question.options, id: \.id) { pokemon in
                    pokemonCell(pokemon)
                }
            }
            .padding(.horizontal)
            
            Spacer()
        }
        .padding(.top)
    }
    
    private func headerView(target: PokemonListItem) -> some View {
        GlassmorphicView {
            VStack(spacing: 16) {
                HStack {
                    VStack(alignment: .leading) {
                        Text("Score")
                            .font(.caption.bold())
                            .foregroundColor(.secondary)
                        Text("\(viewModel.score)")
                            .font(.title3.bold())
                    }
                    Spacer()
                    VStack(alignment: .trailing) {
                        Text("Time")
                            .font(.caption.bold())
                            .foregroundColor(.secondary)
                        Text("\(viewModel.remainingTime)s")
                            .font(.title3.monospacedDigit().bold())
                            .foregroundColor(viewModel.remainingTime < 5 ? .red : .primary)
                    }
                }
                
                Divider()
                
                VStack(spacing: 4) {
                    Text("Find Pokémon:")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    Text(target.displayName)
                        .font(.title2.bold())
                        .foregroundColor(.primary)
                }
            }
            .padding()
        }
    }
    
    private func pokemonCell(_ pokemon: PokemonListItem) -> some View {
        Button {
            withAnimation(.spring()) {
                viewModel.choose(pokemon)
            }
        } label: {
            GlassmorphicView(cornerRadius: 16) {
                AsyncImage(url: pokemon.imageUrl) { img in
                    img.resizable().scaledToFit()
                } placeholder: {
                    ProgressView()
                }
                .frame(width: 80, height: 80)
                .padding(8)
            }
        }
        .buttonStyle(.plain)
    }
    
    private var gameOverView: some View {
        GlassmorphicView {
            VStack(spacing: 24) {
                Text("Game Over")
                    .font(.system(size: 40, weight: .black, design: .rounded))
                
                VStack(spacing: 8) {
                    Text("Your final score")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    Text("\(viewModel.score)")
                        .font(.system(size: 60, weight: .bold, design: .rounded))
                }
                
                Button {
                    viewModel.restart()
                } label: {
                    Text("Play Again")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .clipShape(Capsule())
                }
                .padding(.horizontal)
            }
            .padding(40)
        }
        .padding()
    }
}

struct FastFindView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationStack {
            FastFindView()
        }
    }
}
