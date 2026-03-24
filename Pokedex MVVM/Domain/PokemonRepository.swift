//
//  PokemonRepository.swift
//  Pokedex MVVM
//
//  Created by Anh Lê Việt on 12/5/25.
//

import Foundation

import Foundation

protocol PokemonRepositoryProtocol {
    func getPokemonPage(
        limit: Int,
        offset: Int,
        completion: @escaping (Result<[PokemonListItem], Error>) -> Void
    )
    
    func getPokemonDetail(
        id: Int,
        completion: @escaping (Result<PokemonDetail, Error>) -> Void
    )
    
    func getPokemonDetail(
        name: String,
        completion: @escaping (Result<PokemonDetail, Error>) -> Void
    )
    
    func getMoveDetail(
        name: String,
        completion: @escaping (Result<PokemonMove, Error>) -> Void
    )
    
    func getEvolutionChain(
        id: Int,
        completion: @escaping (Result<[EvolutionNode], Error>) -> Void
    )
}

final class PokemonRepository: PokemonRepositoryProtocol {
    private let apiClient: PokeAPIClientProtocol
    
    init(apiClient: PokeAPIClientProtocol = PokeAPIClient()) {
        self.apiClient = apiClient
    }
    
    func getPokemonPage(
        limit: Int,
        offset: Int,
        completion: @escaping (Result<[PokemonListItem], Error>) -> Void
    ) {
        apiClient.fetchPokemonPage(limit: limit, offset: offset) { [weak self] result in
            guard let self else { return }
            switch result {
            case .success(let dto):
                let group = DispatchGroup()
                var items: [PokemonListItem] = []
                
                for item in dto.results {
                    guard let id = self.extractID(from: item.url) else { continue }
                    group.enter()
                    
                    // Fetch details for each to get types
                    self.apiClient.fetchPokemonDetail(id: id) { detailResult in
                        let type = (try? detailResult.get())?.types.first?.type.name
                        let img = "https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/\(id).png"
                        
                        let listItem = PokemonListItem(
                            id: id,
                            name: item.name,
                            imageUrl: URL(string: img),
                            mainType: type
                        )
                        
                        synchronized(self) {
                            items.append(listItem)
                        }
                        group.leave()
                    }
                }
                
                group.notify(queue: .main) {
                    completion(.success(items.sorted { $0.id < $1.id }))
                }
                
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }
    
    func getEvolutionChain(
        id: Int,
        completion: @escaping (Result<[EvolutionNode], Error>) -> Void
    ) {
        // Step 1: Get species to find evolution_chain URL
        apiClient.fetchPokemonSpecies(id: id) { [weak self] result in
            guard let self else { return }
            switch result {
            case .success(let speciesDTO):
                guard let chainURL = speciesDTO.evolution_chain?.url,
                      let chainID = self.extractID(from: chainURL) else {
                    completion(.failure(NSError(domain: "PokeAPI", code: 404, userInfo: [NSLocalizedDescriptionKey: "No evolution chain found"])))
                    return
                }
                
                // Step 2: Fetch the actual chain
                self.apiClient.fetchEvolutionChain(id: chainID) { chainResult in
                    switch chainResult {
                    case .success(let chainDTO):
                        let nodes = self.mapEvolution(chain: chainDTO.chain)
                        completion(.success(nodes))
                    case .failure(let error):
                        completion(.failure(error))
                    }
                }
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }
    
    private func mapEvolution(chain: EvolutionChainDTO.ChainNode) -> [EvolutionNode] {
        var nodes: [EvolutionNode] = []
        
        func traverse(node: EvolutionChainDTO.ChainNode) {
            let id = extractID(from: node.species.url) ?? 0
            let name = node.species.name
            let img = "https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/\(id).png"
            
            nodes.append(EvolutionNode(
                id: id,
                name: name.capitalized,
                imageUrl: URL(string: img)
            ))
            
            for evolvesTo in node.evolves_to {
                traverse(node: evolvesTo)
            }
        }
        
        traverse(node: chain)
        return nodes
    }
    
    private func extractID(from url: String) -> Int? {
        let components = url.split(separator: "/")
        guard let last = components.last(where: { !$0.isEmpty }) else { return nil }
        return Int(last)
    }
    
    func getPokemonDetail(
        id: Int,
        completion: @escaping (Result<PokemonDetail, Error>) -> Void
    ) {
        apiClient.fetchPokemonDetail(id: id) { [weak self] result in
            guard let self else { return }
            switch result {
            case .success(let detailDTO):
                self.apiClient.fetchPokemonSpecies(id: id) { speciesResult in
                    self.apiClient.fetchPokemonEncounters(id: id) { encountersResult in
                        let model = self.map(
                            detailDTO: detailDTO,
                            speciesDTO: try? speciesResult.get(),
                            encountersDTO: (try? encountersResult.get()) ?? []
                        )
                        completion(.success(model))
                    }
                }
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }
    
    func getPokemonDetail(
        name: String,
        completion: @escaping (Result<PokemonDetail, Error>) -> Void
    ) {
        apiClient.fetchPokemonDetail(name: name) { [weak self] result in
            guard let self else { return }
            switch result {
            case .success(let detailDTO):
                self.apiClient.fetchPokemonSpecies(name: name) { speciesResult in
                    self.apiClient.fetchPokemonEncounters(id: detailDTO.id) { encountersResult in
                        let model = self.map(
                            detailDTO: detailDTO,
                            speciesDTO: try? speciesResult.get(),
                            encountersDTO: (try? encountersResult.get()) ?? []
                        )
                        completion(.success(model))
                    }
                }
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }
        
        // MARK: - Mapping helpers
   
        
        private func map(
            detailDTO: PokemonDetailDTO,
            speciesDTO: PokemonSpeciesDTO?,
            encountersDTO: [LocationEncounterDTO]
        ) -> PokemonDetail {
            // image
            let imageString = detailDTO.sprites
                .other?
                .officialArtwork?
                .front_default
            
            let imageUrl = imageString.flatMap(URL.init(string:))
            
            // types
            let types = detailDTO.types.map { $0.type.name.capitalized }
            
            // stats
            let stats = detailDTO.stats.map {
                PokemonStat(
                    name: $0.stat.name.uppercased(),
                    value: $0.base_stat
                )
            }
            
            // unit convert
            let heightMeters = Double(detailDTO.height) / 10.0
            let weightKg = Double(detailDTO.weight) / 10.0
            
            // species & flavor text (tiếng Anh)
            var species: String?
            var flavor: String?
            
            if let speciesDTO {
                species = speciesDTO.genera
                    .first(where: { $0.language.name == "en" })?
                    .genus
                
                let rawText = speciesDTO.flavor_text_entries
                    .first(where: { $0.language.name == "en" })?
                    .flavor_text
                // loại \n, \f
                flavor = rawText?
                    .replacingOccurrences(of: "\n", with: " ")
                    .replacingOccurrences(of: "\u{0c}", with: " ")
            }
            
            // moves (limit to first 10 level-up moves for the preview)
            let moves = detailDTO.moves.compactMap { moveEntry -> PokemonMove? in
                let detail = moveEntry.version_group_details.first { 
                    $0.move_learn_method.name == "level-up"
                }
                guard let detail = detail else { return nil }
                
                return PokemonMove(
                    name: moveEntry.move.name.replacingOccurrences(of: "-", with: " ").capitalized,
                    apiName: moveEntry.move.name,
                    learnMethod: "Level Up",
                    level: detail.level_learned_at
                )
            }
            .sorted { ($0.level ?? 0) < ($1.level ?? 0) }
            .prefix(10)
            
            // encounters
            let encounters = encountersDTO.map { dto -> PokemonEncounter in
                let bestVersion = dto.version_details.first
                return PokemonEncounter(
                    locationName: dto.location_area.name.replacingOccurrences(of: "-", with: " ").capitalized,
                    chance: bestVersion?.max_chance ?? 0,
                    method: bestVersion?.encounter_details.first?.method.name ?? "Wild",
                    versions: dto.version_details.map { $0.version.name.capitalized }
                )
            }
            .prefix(5)
            
            return PokemonDetail(
                id: detailDTO.id,
                name: detailDTO.name.capitalized,
                imageUrl: imageUrl,
                types: types,
                height: heightMeters,
                weight: weightKg,
                stats: stats,
                species: species,
                flavorText: flavor,
                moves: Array(moves),
                encounters: Array(encounters)
            )
        }
    func getMoveDetail(
        name: String,
        completion: @escaping (Result<PokemonMove, Error>) -> Void
    ) {
        apiClient.fetchMoveDetail(name: name) { result in
            switch result {
            case .success(let dto):
                let desc = dto.effect_entries.first { $0.language.name == "en" }?.effect
                let move = PokemonMove(
                    name: dto.name.replacingOccurrences(of: "-", with: " ").capitalized,
                    apiName: dto.name,
                    learnMethod: "",
                    level: nil,
                    power: dto.power,
                    accuracy: dto.accuracy,
                    type: dto.type.name,
                    description: desc,
                    damageClass: dto.damage_class.name
                )
                completion(.success(move))
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }
}
