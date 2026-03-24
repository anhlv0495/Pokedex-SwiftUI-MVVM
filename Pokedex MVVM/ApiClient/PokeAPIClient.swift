//
//  PokeAPIClient.swift
//  Pokedex MVVM
//
//  Created by Anh Lê Việt on 12/5/25.
//

import Foundation
import Alamofire
import Combine

protocol PokeAPIClientProtocol {
    func fetchPokemonPage(
        limit: Int,
        offset: Int,
        completion: @escaping (Result<PokemonListResponseDTO, Error>) -> Void
    )
    
    func fetchPokemonDetail(
        id: Int,
        completion: @escaping (Result<PokemonDetailDTO, Error>) -> Void
    )
    
    func fetchPokemonDetail(
        name: String,
        completion: @escaping (Result<PokemonDetailDTO, Error>) -> Void
    )
    
    func fetchPokemonSpecies(
        id: Int,
        completion: @escaping (Result<PokemonSpeciesDTO, Error>) -> Void
    )
    
    func fetchPokemonSpecies(
        name: String,
        completion: @escaping (Result<PokemonSpeciesDTO, Error>) -> Void
    )
    
    func fetchMoveDetail(
        name: String,
        completion: @escaping (Result<MoveDetailDTO, Error>) -> Void
    )
    
    func fetchPokemonEncounters(
        id: Int,
        completion: @escaping (Result<[LocationEncounterDTO], Error>) -> Void
    )
    
    func fetchEvolutionChain(
        id: Int,
        completion: @escaping (Result<EvolutionChainDTO, Error>) -> Void
    )
}

final class PokeAPIClient: PokeAPIClientProtocol {
    private let baseURL = "https://pokeapi.co/api/v2"
    
    func fetchPokemonPage(
        limit: Int,
        offset: Int,
        completion: @escaping (Result<PokemonListResponseDTO, Error>) -> Void
    ) {
        let url = "\(baseURL)/pokemon"
        let parameters: Parameters = [
            "limit": limit,
            "offset": offset
        ]
        
        AF.request(url, method: .get, parameters: parameters)
            .validate()
            .responseDecodable(of: PokemonListResponseDTO.self) { response in
                completion(response.result.mapError { $0 })
            }
    }
    
    func fetchPokemonDetail(
        id: Int,
        completion: @escaping (Result<PokemonDetailDTO, Error>) -> Void
    ) {
        let url = "\(baseURL)/pokemon/\(id)"
        AF.request(url, method: .get)
            .validate()
            .responseDecodable(of: PokemonDetailDTO.self) { response in
                completion(response.result.mapError { $0 })
            }
    }
    
    func fetchPokemonDetail(
        name: String,
        completion: @escaping (Result<PokemonDetailDTO, Error>) -> Void
    ) {
        let url = "\(baseURL)/pokemon/\(name.lowercased())"
        AF.request(url, method: .get)
            .validate()
            .responseDecodable(of: PokemonDetailDTO.self) { response in
                completion(response.result.mapError { $0 })
            }
    }
    
    func fetchPokemonSpecies(
        id: Int,
        completion: @escaping (Result<PokemonSpeciesDTO, Error>) -> Void
    ) {
        let url = "\(baseURL)/pokemon-species/\(id)"
        AF.request(url, method: .get)
            .validate()
            .responseDecodable(of: PokemonSpeciesDTO.self) { response in
                completion(response.result.mapError { $0 })
            }
    }
    
    func fetchPokemonSpecies(
        name: String,
        completion: @escaping (Result<PokemonSpeciesDTO, Error>) -> Void
    ) {
        let url = "\(baseURL)/pokemon-species/\(name.lowercased())"
        AF.request(url, method: .get)
            .validate()
            .responseDecodable(of: PokemonSpeciesDTO.self) { response in
                completion(response.result.mapError { $0 })
            }
    }
    
    func fetchMoveDetail(
        name: String,
        completion: @escaping (Result<MoveDetailDTO, Error>) -> Void
    ) {
        let url = "\(baseURL)/move/\(name.lowercased())"
        
        AF.request(url, method: .get)
            .validate()
            .responseDecodable(of: MoveDetailDTO.self) { response in
                completion(response.result.mapError { $0 })
            }
    }
    
    func fetchPokemonEncounters(
        id: Int,
        completion: @escaping (Result<[LocationEncounterDTO], Error>) -> Void
    ) {
        let url = "\(baseURL)/pokemon/\(id)/encounters"
        AF.request(url, method: .get)
            .validate()
            .responseDecodable(of: [LocationEncounterDTO].self) { response in
                completion(response.result.mapError { $0 })
            }
    }
    
    func fetchEvolutionChain(
        id: Int,
        completion: @escaping (Result<EvolutionChainDTO, Error>) -> Void
    ) {
        let url = "\(baseURL)/evolution-chain/\(id)"
        
        AF.request(url, method: .get)
            .validate()
            .responseDecodable(of: EvolutionChainDTO.self) { response in
                completion(response.result.mapError { $0 })
            }
    }
}
