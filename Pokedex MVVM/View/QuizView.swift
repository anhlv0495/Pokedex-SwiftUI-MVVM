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
            LinearGradient(colors: [Color.orange.opacity(0.1), Color.yellow.opacity(0.05)], startPoint: .topLeading, endPoint: .bottomTrailing)
                .ignoresSafeArea()
            
            if viewModel.isLoading {
                ProgressView()
                    .scaleEffect(1.5)
            } else if viewModel.isFinished {
                resultView
            } else if let question = viewModel.currentQuestion {
                questionView(question)
            }
        }
        .navigationTitle("Who's that Pokémon?")
        .onAppear { viewModel.start() }
    }
    
    private func questionView(_ question: QuizQuestion) -> some View {
        VStack(spacing: 24) {
            HStack {
                Text("Score: \(viewModel.score)")
                    .font(.headline)
                Spacer()
                Text("Q \(viewModel.questionIndex + 1)/\(viewModel.totalQuestions)")
                    .font(.subheadline.bold())
                    .foregroundColor(.secondary)
            }
            .padding(.horizontal)
            
            GlassmorphicView {
                AsyncImage(url: question.correct.imageUrl) { phase in
                    if let image = phase.image {
                        image
                            .resizable()
                            .scaledToFit()
                            .frame(width: 200, height: 200)
                            .brightness(viewModel.selectedOptionID == nil ? -1 : 0) // Silhouette effect
                            .animation(.spring(), value: viewModel.selectedOptionID)
                    } else {
                        ProgressView().frame(width: 200, height: 200)
                    }
                }
                .padding(30)
            }
            .padding(.horizontal)
            
            VStack(spacing: 12) {
                ForEach(question.options, id: \.id) { option in
                    answerButton(option: option, correctID: question.correct.id)
                }
            }
            .padding(.horizontal)
            
            if viewModel.selectedOptionID != nil {
                Button {
                    viewModel.nextQuestion()
                } label: {
                    Text(viewModel.questionIndex + 1 >= viewModel.totalQuestions ? "Show Result" : "Next Pokémon")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .clipShape(Capsule())
                }
                .padding(.horizontal)
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }
            
            Spacer()
        }
        .padding(.top)
    }
    
    private func answerButton(option: PokemonListItem, correctID: Int) -> some View {
        let isSelected = viewModel.selectedOptionID == option.id
        let hasAnswered = viewModel.selectedOptionID != nil
        let isCorrect = option.id == correctID
        
        return Button {
            withAnimation(.spring()) {
                viewModel.selectOption(option)
            }
        } label: {
            HStack {
                Text(option.displayName)
                    .font(.body.bold())
                Spacer()
                if hasAnswered {
                    Image(systemName: isCorrect ? "checkmark.circle.fill" : (isSelected ? "xmark.circle.fill" : ""))
                        .foregroundColor(isCorrect ? .green : .red)
                }
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(hasAnswered ? (isCorrect ? Color.green.opacity(0.2) : (isSelected ? Color.red.opacity(0.2) : Color.white.opacity(0.5))) : Color.white.opacity(0.8))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(hasAnswered ? (isCorrect ? Color.green : (isSelected ? Color.red : Color.clear)) : (isSelected ? Color.blue : Color.gray.opacity(0.2)), lineWidth: 2)
            )
        }
        .buttonStyle(.plain)
        .disabled(hasAnswered)
    }
    
    private var resultView: some View {
        GlassmorphicView {
            VStack(spacing: 32) {
                Text("Quiz Results")
                    .font(.system(size: 34, weight: .black, design: .rounded))
                
                ZStack {
                    Circle()
                        .stroke(Color.gray.opacity(0.2), lineWidth: 20)
                        .frame(width: 150, height: 150)
                    
                    Circle()
                        .trim(from: 0, to: CGFloat(viewModel.score) / CGFloat(viewModel.totalQuestions))
                        .stroke(AngularGradient(colors: [.blue, .cyan, .blue], center: .center), style: StrokeStyle(lineWidth: 20, lineCap: .round))
                        .frame(width: 150, height: 150)
                        .rotationEffect(.degrees(-90))
                    
                    VStack {
                        Text("\(viewModel.score)/\(viewModel.totalQuestions)")
                            .font(.system(size: 30, weight: .bold, design: .rounded))
                        Text("Correct")
                            .font(.caption.bold())
                            .foregroundColor(.secondary)
                    }
                }
                
                Text(viewModel.score == viewModel.totalQuestions ? "Perfect! You're a Pokémon Master!" : "Great job! Keep it up!")
                    .font(.headline)
                    .multilineTextAlignment(.center)
                
                Button {
                    viewModel.restart()
                } label: {
                    Text("Try Again")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .clipShape(Capsule())
                }
            }
            .padding(40)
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
