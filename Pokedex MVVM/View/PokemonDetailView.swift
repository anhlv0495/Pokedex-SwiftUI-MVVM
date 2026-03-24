//
//  PokemonDetailView.swift
//  Pokedex MVVM
//
//  Created by Anh Lê Việt on 12/5/25.
//

import SwiftUI
import AVFoundation

struct PokemonDetailView: View {
    let basicInfo: PokemonListItem
    @StateObject private var viewModel: PokemonDetailViewModel
    
    @ObservedObject private var teamManager = TeamManager.shared
    @State private var selectedMove: PokemonMove?
    
    init(basicInfo: PokemonListItem) {
        self.basicInfo = basicInfo
        _viewModel = StateObject(
            wrappedValue: PokemonDetailViewModel(id: basicInfo.id)
        )
    }
    
    private var pokemonType: PokemonType {
        PokemonType(rawValue: viewModel.detail?.types.first?.lowercased() ?? basicInfo.mainType?.lowercased() ?? "normal") ?? .normal
    }
    
    private var isInTeam: Bool {
        teamManager.isInTeam(id: basicInfo.id)
    }
    
    var body: some View {
        ZStack {
            // Background mesh gradient
            pokemonType.meshGradient
                .ignoresSafeArea()
            
            if viewModel.isLoading && viewModel.detail == nil {
                ProgressView()
                    .scaleEffect(1.5)
            } else if let detail = viewModel.detail {
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 24) {
                        heroSection(detail: detail)
                        
                        if isInTeam {
                            Text("COMMITTED TO SQUAD")
                                .font(.caption.bold())
                                .foregroundColor(.white)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 4)
                                .background(Color.blue.opacity(0.6))
                                .clipShape(Capsule())
                                .transition(.scale.combined(with: .opacity))
                        }
                        
                        VStack(spacing: 24) {
                            aboutSection(detail: detail)
                            statsSection(detail: detail)
                            movesSection(detail: detail)
                            locationsSection(detail: detail)
                            evolutionSection
                        }
                        .padding(.horizontal)
                        .padding(.bottom, 40)
                    }
                }
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                HStack {
                    Button {
                        HapticManager.shared.impact(style: .medium)
                        if isInTeam {
                            teamManager.removeFromTeam(id: basicInfo.id)
                        } else {
                            _ = teamManager.addToTeam(id: basicInfo.id)
                        }
                    } label: {
                        Image(systemName: isInTeam ? "person.badge.minus.fill" : "person.badge.plus")
                            .foregroundColor(isInTeam ? .blue : .primary)
                    }
                    
                    Button {
                        HapticManager.shared.notification(type: .success)
                        viewModel.toggleFavorite()
                    } label: {
                        Image(systemName: viewModel.isFavorite ? "heart.fill" : "heart")
                            .foregroundColor(viewModel.isFavorite ? .red : .primary)
                    }
                }
            }
        }
        .onAppear {
            viewModel.load()
        }
        .sheet(item: $selectedMove) { move in
            MoveDetailView(moveName: move.apiName)
        }
    }
    
    // MARK: - UI Sections
    
    private func heroSection(detail: PokemonDetail) -> some View {
        VStack(spacing: 0) {
            ZStack {
                // Decorative PokeBall
                Image(systemName: "circle.circle")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 250, height: 250)
                    .foregroundColor(.white.opacity(0.2))
                    .rotationEffect(.degrees(-20))
                    .offset(x: 80, y: -40)
                
                AsyncImage(url: detail.imageUrl ?? basicInfo.imageUrl) { phase in
                    if let image = phase.image {
                        image
                            .resizable()
                            .scaledToFit()
                            .frame(width: 240, height: 240)
                            .shadow(color: .black.opacity(0.3), radius: 10, x: 0, y: 10)
                    } else {
                        ProgressView()
                            .frame(width: 240, height: 240)
                    }
                }
            }
            .frame(height: 280)
            
            VStack(spacing: 12) {
                Text(String(format: "#%03d", detail.id))
                    .font(.system(.subheadline, design: .monospaced))
                    .fontWeight(.bold)
                    .foregroundColor(.secondary)
                
                HStack {
                    Text(detail.name)
                        .font(.system(size: 40, weight: .black, design: .rounded))
                    
                    Button {
                        playCry(id: detail.id)
                    } label: {
                        Image(systemName: "speaker.wave.2.bubble.left.fill")
                            .font(.title2)
                            .foregroundColor(pokemonType.color)
                    }
                }
                
                HStack(spacing: 12) {
                    ForEach(detail.types, id: \.self) { type in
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
        }
    }
    
    private func aboutSection(detail: PokemonDetail) -> some View {
        GlassmorphicView {
            VStack(alignment: .leading, spacing: 16) {
                Text("About")
                    .font(.title2.bold())
                
                if let flavor = detail.flavorText {
                    Text(flavor)
                        .font(.body)
                        .foregroundColor(.secondary)
                        .lineSpacing(4)
                }
                
                HStack {
                    infoItem(title: "Weight", value: String(format: "%.1f kg", detail.weight), icon: "scalemass.fill")
                    Spacer()
                    infoItem(title: "Height", value: String(format: "%.1f m", detail.height), icon: "ruler.fill")
                    Spacer()
                    infoItem(title: "Species", value: detail.species ?? "-", icon: "leaf.fill")
                }
                .padding(.top, 8)
            }
            .padding(20)
        }
    }
    
    private func infoItem(title: String, value: String, icon: String) -> some View {
        VStack(spacing: 8) {
            HStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.caption)
                Text(title)
                    .font(.caption.bold())
            }
            .foregroundColor(.secondary)
            
            Text(value)
                .font(.subheadline.bold())
        }
    }
    
    private func statsSection(detail: PokemonDetail) -> some View {
        GlassmorphicView {
            VStack(alignment: .leading, spacing: 16) {
                Text("Base Stats")
                    .font(.title2.bold())
                
                VStack(spacing: 12) {
                    ForEach(detail.stats) { stat in
                        HStack {
                            Text(stat.name)
                                .font(.caption.bold())
                                .foregroundColor(.secondary)
                                .frame(width: 80, alignment: .leading)
                            
                            Text("\(stat.value)")
                                .font(.caption.bold())
                                .frame(width: 35, alignment: .trailing)
                            
                            GeometryReader { geo in
                                let normalized = CGFloat(min(Double(stat.value) / 150.0, 1.0))
                                RoundedRectangle(cornerRadius: 10)
                                    .fill(pokemonType.color.opacity(0.3))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 10)
                                            .fill(pokemonType.color)
                                            .frame(width: geo.size.width * normalized),
                                        alignment: .leading
                                    )
                            }
                            .frame(height: 8)
                        }
                    }
                }
            }
            .padding(20)
        }
    }
    
    private func movesSection(detail: PokemonDetail) -> some View {
        GlassmorphicView {
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    Text("Move Set")
                        .font(.title2.bold())
                    Spacer()
                    Text("Level Up")
                        .font(.caption.bold())
                        .foregroundColor(.secondary)
                }
                
                VStack(spacing: 12) {
                    ForEach(detail.moves) { move in
                        Button {
                            HapticManager.shared.impact(style: .light)
                            selectedMove = move
                        } label: {
                            HStack {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(move.name)
                                        .font(.subheadline.bold())
                                    if let level = move.level {
                                        Text("Learned at Level \(level)")
                                            .font(.caption2)
                                            .foregroundColor(.secondary)
                                    }
                                }
                                Spacer()
                                Image(systemName: "info.circle")
                                    .foregroundColor(pokemonType.color)
                            }
                            .padding(.vertical, 4)
                        }
                        .buttonStyle(.plain)
                        
                        if move.id != detail.moves.last?.id {
                            Divider()
                        }
                    }
                }
            }
            .padding(20)
        }
    }
    
    private func locationsSection(detail: PokemonDetail) -> some View {
        GlassmorphicView {
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    Text("Habitat & Locations")
                        .font(.title2.bold())
                    Spacer()
                    Image(systemName: "map.fill")
                        .foregroundColor(pokemonType.color)
                }
                
                if detail.encounters.isEmpty {
                    Text("This Pokemon is exceptionally rare and cannot be found in the wild.")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .italic()
                } else {
                    VStack(alignment: .leading, spacing: 12) {
                        ForEach(detail.encounters) { encounter in
                            VStack(alignment: .leading, spacing: 4) {
                                Text(encounter.locationName)
                                    .font(.subheadline.bold())
                                
                                HStack {
                                    Label("\(encounter.chance)%", systemImage: "percent")
                                    Spacer()
                                    Text(encounter.versions.joined(separator: ", "))
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                                .font(.caption2)
                            }
                            .padding(.vertical, 4)
                            
                            if encounter.id != detail.encounters.last?.id {
                                Divider()
                            }
                        }
                    }
                }
            }
            .padding(20)
        }
    }
    
    private var evolutionSection: some View {
        Group {
            if !viewModel.evolutionChain.isEmpty {
                VStack(alignment: .leading, spacing: 16) {
                    Text("Evolution Chain")
                        .font(.title2.bold())
                    
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 20) {
                            ForEach(Array(viewModel.evolutionChain.enumerated()), id: \.element.id) { index, node in
                                if index > 0 {
                                    Image(systemName: "chevron.right")
                                        .foregroundColor(.secondary)
                                }
                                
                                NavigationLink(destination: PokemonDetailView(basicInfo: PokemonListItem(id: node.id, name: node.name.lowercased(), imageUrl: node.imageUrl, mainType: nil))) {
                                    VStack {
                                        AsyncImage(url: node.imageUrl) { img in
                                            img.resizable().scaledToFit()
                                        } placeholder: {
                                            ProgressView()
                                        }
                                        .frame(width: 80, height: 80)
                                        .background(Color.white.opacity(0.2))
                                        .clipShape(Circle())
                                        
                                        Text(node.name)
                                            .font(.caption.bold())
                                            .foregroundColor(.primary)
                                    }
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.vertical, 8)
                    }
                }
                .padding(20)
                .background(GlassmorphicView(cornerRadius: 24, fill: .clear, content: { EmptyView() }))
            }
        }
    }
    
    private func playCry(id: Int) {
        let urlString = "https://raw.githubusercontent.com/PokeAPI/cries/main/cries/pokemon/latest/\(id).ogg"
        guard let url = URL(string: urlString) else { return }
        
        // Note: .ogg might need specialized player or AVPlayer with right config on modern iOS
        // For standard iOS, we might need to use the .mp3 version if available or a converter
        // Latest PokeAPI provides .ogg. We'll use AVPlayer which supports many formats.
        let player = AVPlayer(url: url)
        player.play()
    }
}

#Preview {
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
