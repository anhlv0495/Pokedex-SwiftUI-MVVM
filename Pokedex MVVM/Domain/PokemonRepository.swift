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
                let items = dto.results.compactMap { item -> PokemonListItem? in
                    guard let id = self.extractID(from: item.url) else { return nil }
                    let img = "https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/\(id).png"
                    return PokemonListItem(
                        id: id,
                        name: item.name,
                        imageUrl: URL(string: img),
                        mainType: nil
                    )
                }
                completion(.success(items))
            case .failure(let error):
                completion(.failure(error))
            }
        }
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
            // gọi /pokemon trước
            apiClient.fetchPokemonDetail(id: id) { [weak self] result in
                guard let self else { return }
                
                switch result {
                case .success(let detailDTO):
                    // sau khi có detail, gọi species (nếu fail vẫn trả detail)
                    self.apiClient.fetchPokemonSpecies(id: id) { speciesResult in
                        switch speciesResult {
                        case .success(let speciesDTO):
                            let model = self.map(detailDTO: detailDTO, speciesDTO: speciesDTO)
                            completion(.success(model))
                        case .failure:
                            let model = self.map(detailDTO: detailDTO, speciesDTO: nil)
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
            speciesDTO: PokemonSpeciesDTO?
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
            let species: String?
            let flavor: String?
            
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
            } else {
                species = nil
                flavor = nil
            }
            
            return PokemonDetail(
                id: detailDTO.id,
                name: detailDTO.name.capitalized,
                imageUrl: imageUrl,
                types: types,
                height: heightMeters,
                weight: weightKg,
                stats: stats,
                species: species,
                flavorText: flavor
            )
        }
}
