//
//  SectionHeaderView.swift
//  UI-Collection-Diffable-Assignment
//

import UIKit

class SectionHeaderView: UICollectionReusableView {
    
    static let reuseIdentifier = "SectionHeaderView"
    
    var onToggleExpand: (() -> Void)?
    var onAddItem: (() -> Void)?
    var onDeleteSection: (() -> Void)?
    
    let titleLabel = UILabel()
    let expandLabel = UILabel()
    let addButton = UIButton(type: .system)
    let deleteButton = UIButton(type: .system)
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupView()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func setupView() {
        backgroundColor = .white
        
        expandLabel.text = ">"
        expandLabel.textColor = .black
        expandLabel.font = UIFont.boldSystemFont(ofSize: 14)
        expandLabel.translatesAutoresizingMaskIntoConstraints = false
        
        titleLabel.textColor = .black
        titleLabel.font = UIFont.boldSystemFont(ofSize: 16)
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        
        addButton.setTitle("Add", for: .normal)
        addButton.setTitleColor(.black, for: .normal)
        addButton.titleLabel?.font = UIFont.boldSystemFont(ofSize: 14)
        addButton.translatesAutoresizingMaskIntoConstraints = false
        addButton.addTarget(self, action: #selector(addClicked), for: .touchUpInside)
        
        deleteButton.setTitle("Delete", for: .normal)
        deleteButton.setTitleColor(.black, for: .normal)
        deleteButton.titleLabel?.font = UIFont.boldSystemFont(ofSize: 14)
        deleteButton.translatesAutoresizingMaskIntoConstraints = false
        deleteButton.addTarget(self, action: #selector(deleteClicked), for: .touchUpInside)
        
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(headerClicked))
        addGestureRecognizer(tapGesture)
        
        addSubview(expandLabel)
        addSubview(titleLabel)
        addSubview(addButton)
        addSubview(deleteButton)
        
        NSLayoutConstraint.activate([
            expandLabel.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 16),
            expandLabel.centerYAnchor.constraint(equalTo: centerYAnchor),
            
            titleLabel.leadingAnchor.constraint(equalTo: expandLabel.trailingAnchor, constant: 8),
            titleLabel.centerYAnchor.constraint(equalTo: centerYAnchor),
            
            deleteButton.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -16),
            deleteButton.centerYAnchor.constraint(equalTo: centerYAnchor),
            
            addButton.trailingAnchor.constraint(equalTo: deleteButton.leadingAnchor, constant: -12),
            addButton.centerYAnchor.constraint(equalTo: centerYAnchor)
        ])
    }
    
    @objc func headerClicked() {
        onToggleExpand?()
    }
    
    @objc func addClicked() {
        onAddItem?()
    }
    
    @objc func deleteClicked() {
        onDeleteSection?()
    }
    
    func configure(title: String, isExpanded: Bool) {
        titleLabel.text = title
        expandLabel.text = isExpanded ? "v" : ">"
    }
}
