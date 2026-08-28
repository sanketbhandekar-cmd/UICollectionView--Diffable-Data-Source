//
//  SettingSection.swift
//  UI-Collection-Diffable-Assignment
//

import Foundation

struct SettingSection: Hashable {
    let identifier = UUID()
    var title: String
    var isExpanded: Bool = true
    
    func hash(into hasher: inout Hasher) {
        hasher.combine(identifier)
    }
    
    static func == (lhs: SettingSection, rhs: SettingSection) -> Bool {
        return lhs.identifier == rhs.identifier
    }
}
