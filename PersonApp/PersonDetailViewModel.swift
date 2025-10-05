//
//  PersonDetailViewModel.swift
//  PersonApp
//
//  Created by Quinton Clifton on 10/5/25.
//

import Combine
import Foundation

struct PersonFormData {
    var id: UUID? = nil
    var name: String = ""
    var gender: String = "Male"
    var dob: Date = Date()
}

final class PersonDetailViewModel {
    @Published var form = PersonFormData()
    @Published private(set) var ageYears: Int = 0
    @Published private(set) var isValid: Bool = false
    static let personFormDataBus: [PassthroughSubject<PersonFormData, Never>] = []

    private let repo: PersonStore
    private var bag = Set<AnyCancellable>()

    init(repo: PersonStore = PersonRepository.shared, editing personID: UUID? = nil) {
        self.repo = repo
        if let id = personID, let p = repo.person(by: id) {
            form = PersonFormData(id: id, name: p.name ?? "", gender: p.gender ?? "Male", dob: p.dob ?? Date())
        }
        Publishers.CombineLatest($form.map(\.name), $form.map(\.dob))
            .map { [weak self] name, dob in
                self?.age(from: dob) ?? 0
            }
            .assign(to: &$ageYears)

        $form
            .map { !$0.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
            .assign(to: &$isValid)
    }
    
    static func apply(editing personID: UUID? = nil){
        
        
    }
    
    func save() {
        guard isValid else { return }
        if let id = form.id {
            repo.update(personID: id, name: form.name, gender: form.gender, dob: form.dob)
        } else {
            repo.insert(name: form.name, gender: form.gender, dob: form.dob)
        }
    }
    
    func reload() { repo.fetch() }


    // Accurate age calc (accounts for month/day)
    private func age(from dob: Date) -> Int {
        let now = Date()
        let comps = Calendar.current.dateComponents([.year, .month, .day], from: dob, to: now)
        return comps.year ?? 0
    }
}
