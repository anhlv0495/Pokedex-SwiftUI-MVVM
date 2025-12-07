//
//  FastFindViewModel.swift
//  Pokedex MVVM
//
//  Created by Anh Lê Việt on 12/5/25.
//

import Foundation
import Combine

@MainActor
final class FastFindViewModel: ObservableObject {
    // UI state
    @Published private(set) var isLoading: Bool = false
    @Published private(set) var errorMessage: String?
    
    @Published private(set) var currentQuestion: FastFindQuestion?
    @Published private(set) var score: Int = 0
    @Published private(set) var lives: Int = 3
    @Published private(set) var round: Int = 0
    
    @Published private(set) var remainingTime: Int = 10
    @Published private(set) var feedbackText: String?
    @Published private(set) var isGameOver: Bool = false
    
    private let maxTimePerRound: Int = 10
    private let repository: PokemonRepositoryProtocol
    
    // pool Pokémon để random
    private var pool: [PokemonListItem] = []
    private var hasLoadedPool: Bool = false
    
    init(repository: PokemonRepositoryProtocol = PokemonRepository()) {
        self.repository = repository
    }
    
    // MARK: - Public API
    
    func startGame() {
        score = 0
        lives = 3
        round = 0
        remainingTime = maxTimePerRound
        isGameOver = false
        feedbackText = nil
        errorMessage = nil
        
        if hasLoadedPool {
            startNewRound()
        } else {
            loadPool()
        }
    }
    
    func tick() {
        // được gọi mỗi 1 giây từ View (Timer)
        guard !isGameOver else { return }
        guard currentQuestion != nil else { return }  // chưa có câu hỏi thì không tick
        
        if remainingTime > 0 {
            remainingTime -= 1
            if remainingTime == 0 {
                handleTimeOut()
            }
        }
    }
    
    func choose(_ pokemon: PokemonListItem) {
        guard !isGameOver else { return }
        guard let question = currentQuestion else { return }
        
        if pokemon.id == question.target.id {
            // ĐÚNG
            score += 1
            feedbackText = "Đúng rồi! +1 điểm"
            startNewRound()
        } else {
            // SAI
            score = max(0, score - 1)
            feedbackText = "Sai rồi! -1 điểm"
            loseLife()
        }
    }
    
    func restart() {
        startGame()
    }
    
    // MARK: - Private helpers
    
    private func loadPool() {
        isLoading = true
        errorMessage = nil
        
        // Lấy 151 Pokémon đầu làm pool cho game
        repository.getPokemonPage(limit: 151, offset: 0) { [weak self] result in
            Task { @MainActor in
                guard let self else { return }
                self.isLoading = false
                switch result {
                case .success(let items):
                    self.pool = items
                    self.hasLoadedPool = true
                    
                    if items.count < 9 {
                        self.errorMessage = "Không đủ Pokémon để tạo câu hỏi."
                    } else {
                        self.startNewRound()
                    }
                case .failure(let error):
                    self.errorMessage = error.localizedDescription
                }
            }
        }
    }
    
    private func startNewRound() {
        guard pool.count >= 9 else {
            errorMessage = "Không đủ Pokémon để tạo câu hỏi."
            return
        }
        guard !isGameOver else { return }
        
        round += 1
        remainingTime = maxTimePerRound
        
        // Chọn 9 Pokémon bất kỳ
        let shuffled = pool.shuffled()
        let options = Array(shuffled.prefix(9))
        guard let target = options.randomElement() else { return }
        
        currentQuestion = FastFindQuestion(target: target,
                                           options: options.shuffled())
    }
    
    private func handleTimeOut() {
        feedbackText = "Hết giờ! Mất 1 mạng"
        loseLife()
    }
    
    private func loseLife() {
        lives -= 1
        if lives <= 0 {
            isGameOver = true
            currentQuestion = nil
        } else {
            startNewRound()
        }
    }
}
