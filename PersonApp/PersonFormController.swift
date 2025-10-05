//
//  PersonFormController.swift
//  PersonApp
//
//  Created by Quinton Clifton on 10/5/25.
//

import UIKit
import Combine

enum PersonFormMode {
    case add
    case edit(Person)
}

final class PersonFormController: UIViewController {
    @IBOutlet weak var nameField: UITextField!
    @IBOutlet weak var genderSegment: UISegmentedControl! // titles: Male/Female/Other
    @IBOutlet weak var dobPicker: UIDatePicker!
    @IBOutlet weak var ageLabel: UILabel!

    public var viewModel: PersonDetailViewModel!
    private var bag = Set<AnyCancellable>()

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Form"
        configureBarButtons()

        // Default VM if not provided by configure(editingID:)
        if viewModel == nil { viewModel = PersonDetailViewModel() }

        // Bind inputs → VM
        nameField.addTarget(self, action: #selector(nameChanged), for: .editingChanged)
        dobPicker.addTarget(self, action: #selector(dobChanged), for: .valueChanged)
        genderSegment.addTarget(self, action: #selector(genderChanged), for: .valueChanged)

        // Bind VM → UI
        viewModel.$form
            .receive(on: DispatchQueue.main)
            .sink { [weak self] f in
                guard let self = self else { return }
                print(f)
                if self.nameField.text != f.name { self.nameField.text = f.name }
                if self.dobPicker.date != f.dob { self.dobPicker.date = f.dob }
                let idx = ["Male","Female","Other"].firstIndex(of: f.gender) ?? 0
                if self.genderSegment.selectedSegmentIndex != idx { self.genderSegment.selectedSegmentIndex = idx }
            }
            .store(in: &bag)

        viewModel.$ageYears
            .map { "\($0) years" }
            .receive(on: DispatchQueue.main)
            .assign(to: \.text, on: ageLabel)
            .store(in: &bag)
    }

    func configure(editingID: UUID) {
        viewModel = PersonDetailViewModel(editing: editingID)
    }

    private func configureBarButtons() {
        navigationItem.rightBarButtonItem = UIBarButtonItem(title: "Save",
                                                            style: .prominent,
                                                            target: self,
                                                            action: #selector(saveTapped))
    }

    @objc private func saveTapped() {
        viewModel.save()
        // Dismiss split and return to list
        presentingViewController?.dismiss(animated: true)
    }

    @objc private func nameChanged() {
        viewModel.form.name = nameField.text ?? ""
    }

    @objc private func dobChanged() {
        viewModel.form.dob = dobPicker.date
    }

    @objc private func genderChanged() {
        let mapping = ["Male","Female","Other"]
        let value = mapping[ max(0, min(mapping.count - 1, genderSegment.selectedSegmentIndex)) ]
        viewModel.form.gender = value
    }
}
