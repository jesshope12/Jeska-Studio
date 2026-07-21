//
//  CollectionRepository.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 21/07/2026.
//

import Foundation

/// Domain contract for accessing Collections.
///
/// Defines how Studio reads and writes collections without prescribing storage.
/// Persistence infrastructure (see `FileCollectionRepository`) implements this
/// protocol using `.collection` packages. Domain and UI depend only on the
/// contract — not on package layout, readers, or writers.
protocol CollectionRepository {
    func fetchAll() throws -> [Collection]
    func fetch(id: UUID) throws -> Collection?
    func create(_ collection: Collection) throws
    func update(_ collection: Collection) throws
    func delete(id: UUID) throws
}
