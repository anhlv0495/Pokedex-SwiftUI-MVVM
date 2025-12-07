//
//  Pokedex_MVVMApp.swift
//  Pokedex MVVM
//
//  Created by Anh Lê Việt on 12/5/25.
//

import SwiftUI

@main
struct Pokedex_MVVMApp: App {
    var body: some Scene {
        WindowGroup {
            PokedexView().preferredColorScheme(.light)
        }
    }
}
