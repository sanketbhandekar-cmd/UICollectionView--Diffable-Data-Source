//
//  SettingItem.swift
//  UI-Collection-Diffable-Assignment
//

import Foundation

struct SettingItem: Hashable {
    let identifier = UUID()
    var title: String
    
    func hash(into hasher: inout Hasher) {
        hasher.combine(identifier)
    }
    
    static func == (lhs: SettingItem, rhs: SettingItem) -> Bool {
        return lhs.identifier == rhs.identifier
    }
}
