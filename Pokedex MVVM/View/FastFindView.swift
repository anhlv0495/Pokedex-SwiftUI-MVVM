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
    
    var body: some View {
        ZStack {
            Color(.systemGroupedBackground)
                .ignoresSafeArea()
            
            if viewModel.isLoading {
                ProgressView("Đang tải dữ liệu Pokémon…")
            } else if let error = viewModel.errorMessage,
                      viewModel.currentQuestion == nil {
                VStack(spacing: 8) {
                    Text("Có lỗi xảy ra")
                        .font(.headline)
                    Text(error)
                        .font(.caption)
                        .multilineTextAlignment(.center)
                    Button("Thử lại") {
                        viewModel.startGame()
                    }
                    .padding(.top, 8)
                }
                .padding()
            } else if viewModel.isGameOver {
                gameOverView
            } else if let question = viewModel.currentQuestion {
                mainGameView(question)
            } else {
                Text("Không có câu hỏi.")
                    .foregroundColor(.secondary)
            }
        }
        .navigationTitle("Catch ’em Fast")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            viewModel.startGame()
        }
        .onReceive(timer) { _ in
            viewModel.tick()
        }
    }
    
    // MARK: - Main game UI
    
    private func mainGameView(_ question: FastFindQuestion) -> some View {
        VStack(spacing: 16) {
            headerView(target: question.target)
                .padding(.horizontal)
                .padding(.top, 8)
            
            if let feedback = viewModel.feedbackText {
                Text(feedback)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            
          
            
            LazyVGrid(columns: columns, spacing: 10) {
                ForEach(question.options, id: \.id) { pokemon in
                    pokemonCell(pokemon)
                }
            }
            .padding(.horizontal)
            
            Spacer(minLength: 0)
        }
    }
    
    private func headerView(target: PokemonListItem) -> some View {
        VStack(spacing: 8) {
            HStack {
                Text("Điểm: \(viewModel.score)")
                    .font(.headline)
                Spacer()
                HStack(spacing: 4) {
                    ForEach(0..<viewModel.lives, id: \.self) { _ in
                        Image(systemName: "heart.fill")
                            .foregroundColor(.red)
                    }
                }
                Spacer()
                Text("⏱ \(viewModel.remainingTime)s")
                    .font(.headline)
            }
            
            VStack(spacing: 4) {
                Text("Hãy tìm Pokémon:")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                Text(target.displayName)
                    .font(.title3.bold())
            }
        }
    }
    
    private func pokemonCell(_ pokemon: PokemonListItem) -> some View {
        Button {
            viewModel.choose(pokemon)
        } label: {
            VStack(spacing: 4) {
                AsyncImage(url: pokemon.imageUrl) { phase in
                    switch phase {
                    case .empty:
                        ProgressView()
                            .frame(width: 70, height: 70)
                    case .success(let image):
                        image
                            .resizable()
                            .scaledToFit()
                            .frame(width: 70, height: 70)
                    case .failure:
                        Image(systemName: "questionmark.circle")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 50, height: 50)
                            .foregroundColor(.secondary)
                    @unknown default:
                        EmptyView()
                    }
                }
                
               
            }
            .padding(8)
            .frame(maxWidth: .infinity)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            .shadow(radius: 2, x: 0, y: 1)
        }
        .buttonStyle(.plain)
    }
    
    // MARK: - Game Over UI
    
    private var gameOverView: some View {
        VStack(spacing: 16) {
            Text("Game Over")
                .font(.largeTitle.bold())
            Text("Điểm của bạn: \(viewModel.score)")
                .font(.headline)
            
            Text("Bạn có thể luyện thêm để phản xạ nhanh hơn 😉")
                .font(.subheadline)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            
            Button {
                viewModel.restart()
            } label: {
                Text("Chơi lại")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .clipShape(Capsule())
            }
            .padding(.horizontal)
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
