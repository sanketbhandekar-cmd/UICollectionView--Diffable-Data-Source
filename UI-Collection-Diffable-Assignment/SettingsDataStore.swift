//
//  SettingsDataStore.swift
//  UI-Collection-Diffable-Assignment
//

import Foundation

class SettingsDataStore {
    
    var sections: [SettingSection] = []
    var itemsMap: [UUID: [SettingItem]] = [:]
    
    init() {
        loadDefaultData()
    }
    
    func loadDefaultData() {
        let sec1 = SettingSection(title: "Account & Cloud")
        let sec2 = SettingSection(title: "Connectivity")
        let sec3 = SettingSection(title: "General & System")
        
        sections = [sec1, sec2, sec3]
        
        itemsMap = [
            sec1.identifier: [
                SettingItem(title: "Apple ID & iCloud"),
                SettingItem(title: "Subscriptions"),
                SettingItem(title: "Family Sharing")
            ],
            sec2.identifier: [
                SettingItem(title: "Wi-Fi"),
                SettingItem(title: "Bluetooth"),
                SettingItem(title: "Cellular Data"),
                SettingItem(title: "Personal Hotspot")
            ],
            sec3.identifier: [
                SettingItem(title: "General"),
                SettingItem(title: "Accessibility"),
                SettingItem(title: "Siri & Search"),
                SettingItem(title: "Control Center")
            ]
        ]
    }
    
    func toggleExpand(sectionId: UUID) {
        for index in 0..<sections.count {
            if sections[index].identifier == sectionId {
                sections[index].isExpanded.toggle()
                break
            }
        }
    }
    
    func addSection(title: String) {
        let newSec = SettingSection(title: title)
        sections.append(newSec)
        itemsMap[newSec.identifier] = []
    }
    
    func deleteSection(sectionId: UUID) {
        sections.removeAll { $0.identifier == sectionId }
        itemsMap.removeValue(forKey: sectionId)
    }
    
    func addItem(sectionId: UUID, title: String) {
        let newItem = SettingItem(title: title)
        itemsMap[sectionId]?.append(newItem)
    }
    
    func deleteItem(itemId: UUID) {
        for (secId, items) in itemsMap {
            var updatedItems = items
            if let index = updatedItems.firstIndex(where: { $0.identifier == itemId }) {
                updatedItems.remove(at: index)
                itemsMap[secId] = updatedItems
                break
            }
        }
    }
}
