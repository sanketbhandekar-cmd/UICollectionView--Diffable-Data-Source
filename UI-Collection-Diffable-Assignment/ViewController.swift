//
//  ViewController.swift
//  UI-Collection-Diffable-Assignment
//

import UIKit

class ViewController: UIViewController, UISearchResultsUpdating, UISearchBarDelegate, UICollectionViewDelegate {
    
    var dataStore = SettingsDataStore()
    var collectionView: UICollectionView!
    var dataSource: UICollectionViewDiffableDataSource<SettingSection, SettingItem>!
    var searchController = UISearchController(searchResultsController: nil)
    
    var searchText = ""

    override func viewDidLoad() {
        super.viewDidLoad()
        setupNavBar()
        setupSearchBar()
        setupCollectionView()
        setupDataSource()
        applySnapshot()
    }

    func setupNavBar() {
        title = "Settings"
        navigationController?.navigationBar.prefersLargeTitles = false
        navigationController?.navigationBar.tintColor = .black
        
        let addBtn = UIBarButtonItem(title: "Add Section", style: .plain, target: self, action: #selector(addSectionClicked))
        addBtn.tintColor = .black
        
        let resetBtn = UIBarButtonItem(title: "Reset", style: .plain, target: self, action: #selector(resetClicked))
        resetBtn.tintColor = .black
        
        navigationItem.rightBarButtonItem = addBtn
        navigationItem.leftBarButtonItem = resetBtn
    }

    func setupSearchBar() {
        searchController.searchResultsUpdater = self
        searchController.obscuresBackgroundDuringPresentation = false
        searchController.hidesNavigationBarDuringPresentation = false
        searchController.automaticallyShowsCancelButton = false
        
        let searchBar = searchController.searchBar
        searchBar.delegate = self
        searchBar.placeholder = "Search Settings"
        searchBar.setImage(UIImage(), for: .search, state: .normal)
        searchBar.tintColor = .black
        searchBar.showsCancelButton = false
        
        navigationItem.searchController = searchController
        navigationItem.hidesSearchBarWhenScrolling = false
        definesPresentationContext = true
    }

    func searchBarTextDidBeginEditing(_ searchBar: UISearchBar) {
        searchBar.setShowsCancelButton(false, animated: false)
    }

    func searchBarTextDidEndEditing(_ searchBar: UISearchBar) {
        searchBar.setShowsCancelButton(false, animated: false)
    }

    func setupCollectionView() {
        let layout = UICollectionViewCompositionalLayout { sectionIndex, environment in
            let itemSize = NSCollectionLayoutSize(widthDimension: .fractionalWidth(1.0), heightDimension: .absolute(44))
            let item = NSCollectionLayoutItem(layoutSize: itemSize)
            
            let groupSize = NSCollectionLayoutSize(widthDimension: .fractionalWidth(1.0), heightDimension: .absolute(44))
            let group = NSCollectionLayoutGroup.horizontal(layoutSize: groupSize, subitems: [item])
            
            let section = NSCollectionLayoutSection(group: group)
            section.contentInsets = NSDirectionalEdgeInsets(top: 4, leading: 16, bottom: 12, trailing: 16)
            
            let headerSize = NSCollectionLayoutSize(widthDimension: .fractionalWidth(1.0), heightDimension: .absolute(40))
            let header = NSCollectionLayoutBoundarySupplementaryItem(layoutSize: headerSize, elementKind: UICollectionView.elementKindSectionHeader, alignment: .top)
            section.boundarySupplementaryItems = [header]
            
            return section
        }
        
        collectionView = UICollectionView(frame: view.bounds, collectionViewLayout: layout)
        collectionView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        collectionView.backgroundColor = .white
        collectionView.delegate = self
        collectionView.allowsSelection = false
        
        collectionView.register(SettingListCell.self, forCellWithReuseIdentifier: SettingListCell.reuseIdentifier)
        collectionView.register(SectionHeaderView.self, forSupplementaryViewOfKind: UICollectionView.elementKindSectionHeader, withReuseIdentifier: SectionHeaderView.reuseIdentifier)
        
        view.addSubview(collectionView)
    }

    func setupDataSource() {
        dataSource = UICollectionViewDiffableDataSource<SettingSection, SettingItem>(collectionView: collectionView) { [weak self] collectionView, indexPath, item in
            guard let cell = collectionView.dequeueReusableCell(withReuseIdentifier: SettingListCell.reuseIdentifier, for: indexPath) as? SettingListCell else {
                return UICollectionViewCell()
            }
            cell.titleLabel.text = item.title
            cell.onDeleteItem = {
                self?.deleteItemClicked(item: item)
            }
            return cell
        }
        
        dataSource.supplementaryViewProvider = { [weak self] collectionView, kind, indexPath in
            guard let self = self else { return nil }
            let snapshot = self.dataSource.snapshot()
            let section = snapshot.sectionIdentifiers[indexPath.section]
            
            guard let header = collectionView.dequeueReusableSupplementaryView(ofKind: kind, withReuseIdentifier: SectionHeaderView.reuseIdentifier, for: indexPath) as? SectionHeaderView else {
                return nil
            }
            
            header.configure(title: section.title, isExpanded: section.isExpanded)
            
            header.onToggleExpand = { [weak header] in
                self.dataStore.toggleExpand(sectionId: section.identifier)
                if let updatedSec = self.dataStore.sections.first(where: { $0.identifier == section.identifier }) {
                    header?.configure(title: updatedSec.title, isExpanded: updatedSec.isExpanded)
                }
                self.applySnapshot()
            }
            
            header.onAddItem = {
                self.addItemClicked(section: section)
            }
            
            header.onDeleteSection = {
                self.deleteSectionClicked(section: section)
            }
            
            return header
        }
    }

    func applySnapshot() {
        var snapshot = NSDiffableDataSourceSnapshot<SettingSection, SettingItem>()
        
        for section in dataStore.sections {
            let items = dataStore.itemsMap[section.identifier] ?? []
            
            if searchText.isEmpty {
                snapshot.appendSections([section])
                if section.isExpanded {
                    snapshot.appendItems(items, toSection: section)
                }
            } else {
                let filteredItems = items.filter { $0.title.lowercased().contains(searchText.lowercased()) }
                if !filteredItems.isEmpty {
                    snapshot.appendSections([section])
                    snapshot.appendItems(filteredItems, toSection: section)
                }
            }
        }
        
        dataSource.apply(snapshot, animatingDifferences: true)
    }

    func updateSearchResults(for searchController: UISearchController) {
        searchText = searchController.searchBar.text ?? ""
        applySnapshot()
    }

    @objc func addSectionClicked() {
        let alert = UIAlertController(title: "Add New Section", message: "Enter section name", preferredStyle: .alert)
        alert.addTextField { tf in
            tf.placeholder = "Section Name"
        }
        alert.addAction(UIAlertAction(title: "Add", style: .default) { [weak self] _ in
            if let name = alert.textFields?.first?.text, !name.isEmpty {
                self?.dataStore.addSection(title: name)
                self?.applySnapshot()
            }
        })
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        present(alert, animated: true)
    }

    @objc func resetClicked() {
        let alert = UIAlertController(title: "Reset Data", message: "Reset to default settings?", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Reset", style: .destructive) { [weak self] _ in
            self?.dataStore.loadDefaultData()
            self?.applySnapshot()
        })
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        present(alert, animated: true)
    }

    func addItemClicked(section: SettingSection) {
        let alert = UIAlertController(title: "Add Item", message: "Enter item name for \(section.title)", preferredStyle: .alert)
        alert.addTextField { tf in
            tf.placeholder = "Item Name"
        }
        alert.addAction(UIAlertAction(title: "Add", style: .default) { [weak self] _ in
            if let name = alert.textFields?.first?.text, !name.isEmpty {
                self?.dataStore.addItem(sectionId: section.identifier, title: name)
                self?.applySnapshot()
            }
        })
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        present(alert, animated: true)
    }

    func deleteItemClicked(item: SettingItem) {
        let alert = UIAlertController(title: "Delete Item?", message: "Are you sure you want to delete '\(item.title)'?", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Delete", style: .destructive) { [weak self] _ in
            self?.dataStore.deleteItem(itemId: item.identifier)
            self?.applySnapshot()
        })
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        present(alert, animated: true)
    }

    func deleteSectionClicked(section: SettingSection) {
        let alert = UIAlertController(title: "Delete Section?", message: "Are you sure you want to delete '\(section.title)'?", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Delete", style: .destructive) { [weak self] _ in
            self?.dataStore.deleteSection(sectionId: section.identifier)
            self?.applySnapshot()
        })
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        present(alert, animated: true)
    }

    func collectionView(_ collectionView: UICollectionView, shouldSelectItemAt indexPath: IndexPath) -> Bool {
        return false
    }
}
