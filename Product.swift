import Foundation

struct Product: Identifiable, Codable {
    var id: Int // prodID
    var name: String // prodName
    var price: Decimal // prodPrice
    var categoryID: Int? // categoryID (옵셔널)
    
    init(id: Int = 0, name: String, price: Decimal, categoryID: Int? = nil) {
        self.id = id
        self.name = name
        self.price = price
        self.categoryID = categoryID
    }
}

