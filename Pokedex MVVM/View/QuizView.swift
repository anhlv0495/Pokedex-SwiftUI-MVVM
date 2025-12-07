//
//  QuizView.swift
//  Pokedex MVVM
//
//  Created by Anh Lê Việt on 12/5/25.
//

import SwiftUI

struct QuizView: View {
    @StateObject private var viewModel = QuizViewModel()
    
    var body: some View {
        ZStack {
            Color(.systemGroupedBackground)
                .ignoresSafeArea()
            
            if viewModel.isLoading {
                ProgressView("Loading quiz…")
            } else if let error = viewModel.errorMessage, viewModel.currentQuestion == nil {
                VStack(spacing: 8) {
                    Text("Có lỗi xảy ra")
                        .font(.headline)
                    Text(error)
                        .font(.caption)
                        .multilineTextAlignment(.center)
                    Button("Thử lại") {
                        viewModel.start()
                    }
                    .padding(.top, 8)
                }
                .padding()
            } else if viewModel.isFinished {
                resultView
            } else if let question = viewModel.currentQuestion {
                questionView(question)
            } else {
                Text("Không có câu hỏi.")
                    .foregroundColor(.secondary)
            }
        }
        .navigationTitle("Quiz")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            viewModel.start()
        }
    }
    
    // MARK: - Question UI
    
    private func questionView(_ question: QuizQuestion) -> some View {
        VStack(spacing: 16) {
            // header: điểm + số câu
            HStack {
                Text("Score: \(viewModel.score)")
                    .font(.headline)
                Spacer()
                Text("Q \(viewModel.questionIndex + 1)/\(viewModel.totalQuestions)")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            .padding(.horizontal)
            .padding(.top)
            
            Spacer(minLength: 0)
            
            Text("Who is this Pokémon?")
                .font(.title3.bold())
            
            AsyncImage(url: question.correct.imageUrl) { phase in
                switch phase {
                case .empty:
                    ProgressView()
                        .frame(width: 160, height: 160)
                case .success(let image):
                    image
                        .resizable()
                        .scaledToFit()
                        .frame(width: 160, height: 160)
                case .failure:
                    Image(systemName: "questionmark.circle")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 120, height: 120)
                        .foregroundColor(.secondary)
                @unknown default:
                    EmptyView()
                }
            }
            .padding(.vertical, 8)
            
            VStack(spacing: 12) {
                ForEach(question.options, id: \.id) { option in
                    answerButton(option: option, correctID: question.correct.id)
                }
            }
            .padding(.horizontal)
            
            if let last = viewModel.lastAnswerCorrect {
                Text(last ? "Correct! 🎉" : "Oops, that's not right.")
                    .font(.subheadline)
                    .foregroundColor(last ? .green : .red)
                    .padding(.top, 4)
            }
            
            Button(action: {
                viewModel.nextQuestion()
            }) {
                Text(viewModel.questionIndex + 1 >= viewModel.totalQuestions ? "Finish" : "Next")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .clipShape(Capsule())
            }
            .disabled(viewModel.selectedOptionID == nil && !viewModel.isFinished)
            .opacity(viewModel.selectedOptionID == nil && !viewModel.isFinished ? 0.5 : 1.0)
            .padding(.horizontal)
            .padding(.bottom)
            
            Spacer(minLength: 0)
        }
    }
    
    private func answerButton(option: PokemonListItem, correctID: Int) -> some View {
        let isSelected = viewModel.selectedOptionID == option.id
        let hasAnswered = viewModel.selectedOptionID != nil
        let isCorrect = option.id == correctID
        
        return Button {
            viewModel.selectOption(option)
        } label: {
            HStack {
                Text(option.displayName)
                    .font(.body)
                Spacer()
            }
            .padding()
            .background(backgroundColorForOption(isSelected: isSelected,
                                                 isCorrect: isCorrect,
                                                 hasAnswered: hasAnswered))
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(borderColorForOption(isSelected: isSelected,
                                                 isCorrect: isCorrect,
                                                 hasAnswered: hasAnswered),
                            lineWidth: isSelected ? 2 : 1)
            )
            .foregroundColor(.primary)
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
        .disabled(hasAnswered) // trả lời rồi thì khoá các nút
    }
    
    private func backgroundColorForOption(isSelected: Bool,
                                          isCorrect: Bool,
                                          hasAnswered: Bool) -> Color {
        if hasAnswered {
            if isCorrect {
                return Color.green.opacity(0.25)
            } else if isSelected {
                return Color.red.opacity(0.25)
            }
        }
        return Color.white
    }
    
    private func borderColorForOption(isSelected: Bool,
                                      isCorrect: Bool,
                                      hasAnswered: Bool) -> Color {
        if hasAnswered {
            if isCorrect {
                return .green
            } else if isSelected {
                return .red
            }
        }
        return isSelected ? .blue : Color.gray.opacity(0.3)
    }
    
    // MARK: - Result UI
    
    private var resultView: some View {
        VStack(spacing: 16) {
            Text("Quiz Finished")
                .font(.title.bold())
            Text("Your score: \(viewModel.score) / \(viewModel.totalQuestions)")
                .font(.headline)
            
            if viewModel.score == viewModel.totalQuestions {
                Text("Perfect! You’re a true Pokémon Master 🔥")
            } else if viewModel.score > viewModel.totalQuestions / 2 {
                Text("Nice! You know your Pokémon pretty well 😄")
            } else {
                Text("Not bad! Keep training and try again 💪")
            }
            
            Button("Play again") {
                viewModel.restart()
            }
            .font(.headline)
            .frame(maxWidth: .infinity)
            .padding()
            .background(Color.blue)
            .foregroundColor(.white)
            .clipShape(Capsule())
            .padding(.horizontal)
        }
        .padding()
    }
}

struct QuizView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationStack {
            QuizView()
        }
    }
}
