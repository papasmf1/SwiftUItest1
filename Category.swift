import Foundation

struct Category: Identifiable, Codable {
    var id: Int // categoryID
    var name: String // categoryName
    
    init(id: Int = 0, name: String) {
        self.id = id
        self.name = name
    }
}

