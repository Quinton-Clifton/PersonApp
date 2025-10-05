//
//  PersonRepository.swift
//  PersonApp
//
//  Created by Quinton Clifton on 10/5/25.
//

import CoreData
import Combine

protocol PersonStore {
    var peoplePublisher: AnyPublisher<[Person], Never> { get }
    func fetch()
    func insert(name: String, gender: String, dob: Date)
    func update(personID: UUID, name: String, gender: String, dob: Date)
    func delete(personID: UUID)
    func person(by id: UUID) -> Person?
}

final class PersonRepository: PersonStore {
    static let shared = PersonRepository()
    private let stack = CoreDataStack.shared
    private let subject = CurrentValueSubject<[Person], Never>([])
    var peoplePublisher: AnyPublisher<[Person], Never> { subject.eraseToAnyPublisher() }

    func fetch() {
        let req: NSFetchRequest<Person> = Person.fetchRequest()
        req.sortDescriptors = [NSSortDescriptor(key: "updatedAt", ascending: false)]
        do {
            let items = try stack.context.fetch(req)
            subject.send(items)
        } catch {
            print("Fetch error:", error)
            subject.send([])
        }
    }

    func insert(name: String, gender: String, dob: Date) {
        let context = stack.context
        let p = Person(context: context)
        p.id = UUID()
        p.name = name
        p.gender = gender
        p.dob = dob
        p.updatedAt = Date()
        stack.saveIfNeeded()
        fetch() // refresh publisher
    }

    func update(personID: UUID, name: String, gender: String, dob: Date) {
        guard let p = person(by: personID) else { return }
        p.name = name
        p.gender = gender
        p.dob = dob
        p.updatedAt = Date()
        stack.saveIfNeeded()
        fetch()
    }

    func delete(personID: UUID) {
        guard let p = person(by: personID) else { return }
        stack.context.delete(p)
        stack.saveIfNeeded()
        fetch()
    }

    func person(by id: UUID) -> Person? {
        let req: NSFetchRequest<Person> = Person.fetchRequest()
        req.fetchLimit = 1
        req.predicate = NSPredicate(format: "id == %@", id as CVarArg)
        return try? stack.context.fetch(req).first
    }
}
