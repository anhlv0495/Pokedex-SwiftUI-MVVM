//
//  QuizViewModel.swift
//  Pokedex MVVM
//
//  Created by Anh Lê Việt on 12/5/25.
//

import Foundation
import Combine

@MainActor
final class QuizViewModel: ObservableObject {
    @Published private(set) var isLoading: Bool = false
    @Published private(set) var errorMessage: String?
    
    @Published private(set) var currentQuestion: QuizQuestion?
    @Published private(set) var questionIndex: Int = 0
    @Published private(set) var totalQuestions: Int = 10
    @Published private(set) var score: Int = 0
    
    @Published private(set) var selectedOptionID: Int?      // id Pokémon user đã chọn
    @Published private(set) var lastAnswerCorrect: Bool?    // true / false / nil
    @Published private(set) var isFinished: Bool = false
    
    private let repository: PokemonRepositoryProtocol
    private var pool: [PokemonListItem] = []
    private var hasLoadedPool: Bool = false
    
    init(repository: PokemonRepositoryProtocol = PokemonRepository(),
         totalQuestions: Int = 10) {
        self.repository = repository
        self.totalQuestions = totalQuestions
    }
    
    // MARK: - Public
    
    func start() {
        score = 0
        questionIndex = 0
        isFinished = false
        selectedOptionID = nil
        lastAnswerCorrect = nil
        
        if hasLoadedPool {
            generateQuestion()
        } else {
            loadPool()
        }
    }
    
    func selectOption(_ option: PokemonListItem) {
        guard let question = currentQuestion else { return }
        // không cho chọn lại nếu đã trả lời
        guard selectedOptionID == nil else { return }
        
        selectedOptionID = option.id
        let isCorrect = (option.id == question.correct.id)
        lastAnswerCorrect = isCorrect
        
        if isCorrect {
            score += 1
        }
    }
    
    func nextQuestion() {
        guard !isFinished else { return }
        
        // reset state câu hiện tại
        selectedOptionID = nil
        lastAnswerCorrect = nil
        
        let nextIndex = questionIndex + 1
        if nextIndex >= totalQuestions {
            isFinished = true
        } else {
            questionIndex = nextIndex
            generateQuestion()
        }
    }
    
    func restart() {
        start()
    }
    
    // MARK: - Private
    
    private func loadPool() {
        isLoading = true
        errorMessage = nil
        
        // lấy 100 Pokémon đầu làm pool cho quiz
        repository.getPokemonPage(limit: 100, offset: 0) { [weak self] result in
            Task { @MainActor in
                guard let self else { return }
                self.isLoading = false
                switch result {
                case .success(let items):
                    self.pool = items
                    self.hasLoadedPool = true
                    if items.count < 4 {
                        self.errorMessage = "Không đủ dữ liệu để tạo quiz."
                    } else {
                        self.generateQuestion()
                    }
                case .failure(let error):
                    self.errorMessage = error.localizedDescription
                }
            }
        }
    }
    
    private func generateQuestion() {
        guard pool.count >= 4 else {
            errorMessage = "Không đủ Pokémon để tạo câu hỏi."
            return
        }
        
        // lấy ngẫu nhiên 4 Pokémon khác nhau
        let shuffled = pool.shuffled()
        let options = Array(shuffled.prefix(4))
        guard let correct = options.randomElement() else {
            errorMessage = "Không tạo được câu hỏi."
            return
        }
        
        currentQuestion = QuizQuestion(correct: correct, options: options.shuffled())
    }
}
