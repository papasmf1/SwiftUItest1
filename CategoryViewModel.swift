import Foundation
import Combine
import SwiftUI

class CategoryViewModel: ObservableObject {
    @Published var categories: [Category] = []
    private let dataStore = CategoryDataStore.shared
    
    init() {
        loadCategories()
    }
    
    func loadCategories() {
        dataStore.loadCategories()
        categories = dataStore.categories
    }
    
    func addCategory(name: String) {
        if let _ = dataStore.addCategory(name: name) {
            loadCategories()
        }
    }
    
    func deleteCategory(at offsets: IndexSet) {
        for index in offsets {
            let category = categories[index]
            if dataStore.deleteCategory(id: category.id) {
                loadCategories()
            }
        }
    }
    
    func deleteCategory(category: Category) {
        if dataStore.deleteCategory(id: category.id) {
            loadCategories()
        }
    }
    
    func updateCategory(category: Category, name: String) {
        if dataStore.updateCategory(id: category.id, name: name) {
            loadCategories()
        }
    }
}

