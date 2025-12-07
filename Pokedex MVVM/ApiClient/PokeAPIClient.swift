//
//  PokeAPIClient.swift
//  Pokedex MVVM
//
//  Created by Anh Lê Việt on 12/5/25.
//

import Foundation
import Alamofire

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
        
        func fetchPokemonSpecies(
            id: Int,
            completion: @escaping (Result<PokemonSpeciesDTO, Error>) -> Void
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
               .responseData { response in
                   switch response.result {
                   case .success(let data):
                       do {
                           let dto = try JSONDecoder().decode(PokemonDetailDTO.self, from: data)
                           completion(.success(dto))
                       } catch {
                           completion(.failure(error))
                       }
                   case .failure(let error):
                       completion(.failure(error))
                   }
               }
       }
       
       func fetchPokemonSpecies(
           id: Int,
           completion: @escaping (Result<PokemonSpeciesDTO, Error>) -> Void
       ) {
           let url = "\(baseURL)/pokemon-species/\(id)"
           
           AF.request(url, method: .get)
               .validate()
               .responseData { response in
                   switch response.result {
                   case .success(let data):
                       do {
                           let dto = try JSONDecoder().decode(PokemonSpeciesDTO.self, from: data)
                           completion(.success(dto))
                       } catch {
                           completion(.failure(error))
                       }
                   case .failure(let error):
                       completion(.failure(error))
                   }
               }
       }
}

