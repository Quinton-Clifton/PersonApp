//
//  PersonListSideViewController.swift
//  PersonApp
//
//  Created by Quinton Clifton on 10/5/25.
//

//
//  PersonListController.swift
//  PersonApp
//
//  Created by Quinton Clifton on 10/5/25.
//

import UIKit
import Combine

final class PersonListSideViewController: UITableViewController {
    
    private let personListViewModel: PersonListViewModel = PersonListViewModel()
    public var personDetailViewModel: PersonDetailViewModel =  PersonDetailViewModel()
    private var bag = Set<AnyCancellable>()
    private var data: [Person] = []

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "People"
        tableView.dataSource = self
        tableView.delegate = self
        let nib = UINib(nibName: "PersonCellTableViewCell", bundle: nil) // file PersonCell.xib
          tableView.register(nib, forCellReuseIdentifier: "PersonCell")

        personListViewModel.$records
            .receive(on: DispatchQueue.main)
            .sink { [weak self] in
                self?.data = $0
                self?.tableView.reloadData()
            }
            .store(in: &bag)

        personListViewModel.reload()

    }
    
    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { data.count }

    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let c = tableView.dequeueReusableCell(withIdentifier: "PersonCell", for: indexPath)
        let p = data[indexPath.row]
        var cfg = c.defaultContentConfiguration()
        cfg.text = p.name
        if let dob = p.dob {
            let age = Calendar.current.dateComponents([.year], from: dob, to: Date()).year ?? 0
            cfg.secondaryText = "\(p.gender ?? "") • \(age) yrs"
        } else {
            cfg.secondaryText = p.gender ?? ""
        }
        c.contentConfiguration = cfg
        c.accessoryType = .disclosureIndicator
        return c
    }

    // Edit: navigate to split pre-populated
    override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        guard let id = data[indexPath.row].id else { return }
        
        self.configure(editingID: id)

        print(id)
    }
    
    func configure(editingID: UUID) {
        personDetailViewModel = PersonDetailViewModel(editing: editingID)
        
    }


}
