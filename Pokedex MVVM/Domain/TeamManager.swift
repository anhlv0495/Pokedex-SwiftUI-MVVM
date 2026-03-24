//
//  TeamManager.swift
//  Pokedex MVVM
//
//  Created by Anh Lê Việt on 3/24/26.
//

import Foundation
import Combine

class TeamManager: ObservableObject {
    static let shared = TeamManager()
    
    @Published var teamIDs: [Int] = []
    private let key = "com.pokedex.team"
    private let maxTeamSize = 6
    
    private init() {
        load()
    }
    
    func addToTeam(id: Int) -> Bool {
        guard teamIDs.count < maxTeamSize else { return false }
        guard !teamIDs.contains(id) else { return false }
        
        teamIDs.append(id)
        save()
        return true
    }
    
    func removeFromTeam(id: Int) {
        teamIDs.removeAll { $0 == id }
        save()
    }
    
    func isInTeam(id: Int) -> Bool {
        teamIDs.contains(id)
    }
    
    private func save() {
        UserDefaults.standard.set(teamIDs, forKey: key)
    }
    
    private func load() {
        if let array = UserDefaults.standard.array(forKey: key) as? [Int] {
            teamIDs = array
        }
    }
}
