//
//  PersonListController.swift
//  PersonApp
//
//  Created by Quinton Clifton on 10/5/25.
//

import UIKit
import Combine
enum Role { case primary, secondary, supplementary }

final class PersonListController: UIViewController {
   
    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var AddPersonNavButton: UIBarButtonItem!
    public let viewModel = PersonListViewModel()
    private var bag = Set<AnyCancellable>()
    private var data: [Person] = []

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "People"
        tableView.dataSource = self
        tableView.delegate = self
        let nib = UINib(nibName: "PersonCellTableViewCell", bundle: nil) // file PersonCell.xib
          tableView.register(nib, forCellReuseIdentifier: "PersonCell")

        viewModel.$records
            .receive(on: DispatchQueue.main)
            .sink { [weak self] in
                self?.data = $0
                self?.tableView.reloadData()
            }
            .store(in: &bag)

        viewModel.reload()

    }

    @IBAction func addPerson(_ sender: Any) {
        let split = storyboard!.instantiateViewController(withIdentifier: "PersonSplitViewController") as! UISplitViewController
        // Tell the form it's "add" (no ID). We'll pass nil via a shared coordinator below.
        let plsvc = PersonListSideViewController()
        split.setViewController(PersonListSideViewController(), for: .primary)
        showDetail(split)
    }
        
    private func showDetail(_ split: UISplitViewController) {
        // Optional: present modally formSheet for iPad polish
        split.modalPresentationStyle = .fullScreen
        present(split, animated: true)
    }
}

extension PersonListController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { data.count }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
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
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        guard let id = data[indexPath.row].id else { return }

        let split = storyboard!.instantiateViewController(withIdentifier: "PersonSplitViewController") as! UISplitViewController
        // Pass the ID to the form via a simple coordinator pattern:
        if let formNav = split.viewController(for: .secondary) as? UINavigationController,
           let formVC = formNav.topViewController as? PersonFormController {
            formVC.configure(editingID: id)
        }else{
            split.setViewController(PersonListSideViewController(), for: .primary)
            let formVC = split.viewControllers[1] as! PersonFormController
            formVC.configure(editingID: id)
        }
        print(split.viewControllers)
        showDetail(split)
    }

    // Swipe to delete
    func tableView(_ tableView: UITableView, trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath)
    -> UISwipeActionsConfiguration? {
        let delete = UIContextualAction(style: .destructive, title: "Delete") { [weak self] _,_,done in
            self?.viewModel.delete(at: indexPath.row)
            done(true)
        }
        return UISwipeActionsConfiguration(actions: [delete])
    }
}

// Helper to fetch split children by role
private extension UISplitViewController {
    
    
     func viewController(_ role: Role) -> UIViewController? {
         switch role {
         case .primary:       return self.viewController(for: .primary)
         case .supplementary: return self.viewController(for: .supplementary)
         case .secondary:     return self.viewController(for: .secondary)
         }
     }
}
