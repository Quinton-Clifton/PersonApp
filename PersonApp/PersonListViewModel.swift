//
//  PersonListViewModel.swift
//  PersonApp
//
//  Created by Quinton Clifton on 10/5/25.
//

import Combine
import Foundation

final class PersonListViewModel {
    @Published private(set) var records: [Person] = []

    private let repo: PersonStore
    private var bag = Set<AnyCancellable>()

    init(repo: PersonStore = PersonRepository.shared) {
        self.repo = repo
        repo.peoplePublisher
            .receive(on: DispatchQueue.main)
            .assign(to: &$records)
    }

    func reload() { repo.fetch() }

    func delete(at index: Int) {
        guard records.indices.contains(index), let id = records[index].id else { return }
        repo.delete(personID: id)
    }
}
