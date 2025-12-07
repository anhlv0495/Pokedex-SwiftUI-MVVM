//
//  PokemonDetailView.swift
//  Pokedex MVVM
//
//  Created by Anh Lê Việt on 12/5/25.
//

import SwiftUI

struct PokemonDetailView: View {
    let basicInfo: PokemonListItem   // từ màn list truyền sang
    
    @StateObject private var viewModel: PokemonDetailViewModel
    
    init(basicInfo: PokemonListItem) {
        self.basicInfo = basicInfo
        _viewModel = StateObject(
            wrappedValue: PokemonDetailViewModel(id: basicInfo.id)
        )
    }
    
    @State private var isFavorite: Bool = false
    
    var body: some View {
        ZStack {
            Color(.systemGroupedBackground)
                .ignoresSafeArea()
            
            if viewModel.isLoading && viewModel.detail == nil {
                ProgressView("Loading \(basicInfo.displayName)…")
            } else if let error = viewModel.errorMessage, viewModel.detail == nil {
                VStack(spacing: 8) {
                    Text("Có lỗi xảy ra")
                        .font(.headline)
                    Text(error)
                        .font(.caption)
                        .multilineTextAlignment(.center)
                    Button("Thử lại") {
                        viewModel.load()
                    }
                    .padding(.top, 8)
                }
                .padding()
            } else if let detail = viewModel.detail {
                ScrollView {
                    VStack(spacing: 0) {
                        heroSection(detail: detail)
                            .padding(.bottom, 30)
                        
                        infoCard(detail: detail)
                            .padding(.horizontal)
                            .padding(.bottom, 40)
                    }
                }
            } else {
                // fallback (không nên xảy ra)
                Text(basicInfo.displayName)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text(viewModel.detail?.name ?? basicInfo.displayName)
                    .font(.headline)
            }
        }
        .onAppear {
            viewModel.load()
        }
    }
    
    // MARK: - UI pieces
    
    private func heroSection(detail: PokemonDetail) -> some View {
        ZStack {
            LinearGradient(
                colors: [
                    color(forType: detail.types.first ?? basicInfo.mainType).opacity(0.9),
                    color(forType: detail.types.first ?? basicInfo.mainType).opacity(0.5)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .frame(height: 300)
            .clipShape(RoundedRectangle(cornerRadius: 32, style: .continuous))
            .shadow(radius: 6, x: 0, y: 4)
            .padding(.horizontal)
            .padding(.top)
            
            VStack(spacing: 8) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(String(format: "#%03d", detail.id))
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.8))
                        
                        Text(detail.name)
                            .font(.largeTitle.bold())
                            .foregroundColor(.white)
                        
                        HStack(spacing: 6) {
                            ForEach(detail.types, id: \.self) { type in
                                Text(type)
                                    .font(.subheadline.weight(.semibold))
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 4)
                                    .background(Color.white.opacity(0.25))
                                    .clipShape(Capsule())
                                    .foregroundColor(.white)
                            }
                        }
                    }
                    Spacer()
                    
                    Button {
                        isFavorite.toggle()
                        // TODO: lưu vào local sau
                    } label: {
                        Image(systemName: isFavorite ? "star.fill" : "star")
                            .font(.title2)
                            .foregroundColor(.yellow)
                            .padding(8)
                            .background(Color.white.opacity(0.2))
                            .clipShape(Circle())
                    }
                }
                .padding(.horizontal, 40)
                
                AsyncImage(url: detail.imageUrl ?? basicInfo.imageUrl) { phase in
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
                            .foregroundColor(.white.opacity(0.8))
                    @unknown default:
                        EmptyView()
                    }
                }
                .offset(y: 20)
            }
        }
    }
    
    private func infoCard(detail: PokemonDetail) -> some View {
        VStack(alignment: .leading, spacing: 20) {
            // About
            VStack(alignment: .leading, spacing: 8) {
                Text("About")
                    .font(.title3.bold())
                
                HStack {
                    VStack(alignment: .leading) {
                        Text("Species")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Text(detail.species ?? "–")
                            .font(.subheadline)
                    }
                    Spacer()
                    VStack(alignment: .leading) {
                        Text("Height")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Text(String(format: "%.1f m", detail.height))
                            .font(.subheadline)
                    }
                    Spacer()
                    VStack(alignment: .leading) {
                        Text("Weight")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Text(String(format: "%.1f kg", detail.weight))
                            .font(.subheadline)
                    }
                }
            }
            
            // Description
            if let flavor = detail.flavorText {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Description")
                        .font(.title3.bold())
                    
                    Text(flavor)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            
            // Stats
            VStack(alignment: .leading, spacing: 12) {
                Text("Base Stats")
                    .font(.title3.bold())
                
                ForEach(detail.stats) { stat in
                    HStack {
                        Text(stat.name)
                            .font(.caption)
                            .frame(width: 100, alignment: .leading)
                        
                        Text(String(format: "%3d", stat.value))
                            .font(.caption)
                            .frame(width: 32, alignment: .trailing)
                        
                        GeometryReader { geo in
                            let maxWidth = geo.size.width
                            let normalized = min(Double(stat.value) / 120.0, 1.0)
                            RoundedRectangle(cornerRadius: 8)
                                .fill(color(forType: detail.types.first ?? basicInfo.mainType).opacity(0.8))
                                .frame(width: maxWidth * normalized, height: 8)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(
                                    RoundedRectangle(cornerRadius: 8)
                                        .fill(Color.gray.opacity(0.15))
                                )
                        }
                        .frame(height: 10)
                    }
                }
            }
        }
        .padding(20)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .shadow(radius: 6, x: 0, y: 4)
    }
}

// Preview mock
struct PokemonDetailView_Previews: PreviewProvider {
    static var previews: some View {
        let basic = PokemonListItem(
            id: 1,
            name: "bulbasaur",
            imageUrl: URL(string: "https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/1.png"),
            mainType: "grass"
        )
        NavigationStack {
            PokemonDetailView(basicInfo: basic)
        }
    }
}
