//
//  ProjectRepository.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 20/07/2026.
//

import Foundation

/// Domain contract for accessing Projects.
///
/// Defines how Studio reads and writes projects without prescribing storage.
/// Concrete infrastructure types implement this protocol; the domain and UI
/// depend only on the contract.
protocol ProjectRepository {
    func fetchAll() -> [Project]
    func fetch(id: UUID) -> Project?
    func create(_ project: Project)
    func update(_ project: Project)
    func delete(id: UUID)
}
