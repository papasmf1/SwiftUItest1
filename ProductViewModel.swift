import Foundation
import Combine
import SwiftUI

class ProductViewModel: ObservableObject {
    @Published var products: [Product] = []
    private let dataStore = ProductDataStore.shared
    
    init() {
        loadProducts()
    }
    
    func loadProducts() {
        dataStore.loadProducts()
        products = dataStore.products
    }
    
    func addProduct(name: String, price: Decimal, categoryID: Int? = nil) {
        if let _ = dataStore.addProduct(name: name, price: price, categoryID: categoryID) {
            loadProducts()
        }
    }
    
    func deleteProduct(at offsets: IndexSet) {
        for index in offsets {
            let product = products[index]
            if dataStore.deleteProduct(id: product.id) {
                loadProducts()
            }
        }
    }
    
    func deleteProduct(product: Product) {
        if dataStore.deleteProduct(id: product.id) {
            loadProducts()
        }
    }
    
    func updateProduct(product: Product, name: String, price: Decimal, categoryID: Int? = nil) {
        if dataStore.updateProduct(id: product.id, name: name, price: price, categoryID: categoryID) {
            loadProducts()
        }
    }
}

