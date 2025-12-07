//
//  QuizModel.swift
//  Pokedex MVVM
//
//  Created by Anh Lê Việt on 12/5/25.
//

import Foundation

struct QuizQuestion {
    let correct: PokemonListItem
    let options: [PokemonListItem]    // luôn 4 con, có correct + 3 sai
}
