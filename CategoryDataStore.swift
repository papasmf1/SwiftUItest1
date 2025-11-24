import Foundation
import Combine
import FMDB

class CategoryDataStore: ObservableObject {
    static let shared = CategoryDataStore()
    
    private let databaseName = "products.db"
    private var database: FMDatabase?
    
    @Published var categories: [Category] = []
    
    private init() {
        initializeDatabase()
        loadCategories()
    }
    
    deinit {
        database?.close()
    }
    
    private func getDocumentsDirectory() -> URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    }
    
    private func getDatabasePath() -> URL {
        getDocumentsDirectory().appendingPathComponent(databaseName)
    }
    
    private func ensureDatabaseOpen() -> Bool {
        guard let database = database else {
            return false
        }
        
        if !database.goodConnection {
            guard database.open() else {
                print("데이터베이스 열기 실패: \(database.lastError())")
                return false
            }
        }
        
        return true
    }
    
    private func initializeDatabase() {
        let databasePath = getDatabasePath()
        database = FMDatabase(path: databasePath.path)
        
        guard let database = database else {
            print("데이터베이스 초기화 실패")
            return
        }
        
        guard database.open() else {
            print("데이터베이스 열기 실패: \(database.lastError())")
            return
        }
        
        // Categories 테이블 생성
        let createTableSQL = """
        CREATE TABLE IF NOT EXISTS Categories (
            categoryID INTEGER PRIMARY KEY AUTOINCREMENT,
            categoryName TEXT NOT NULL
        )
        """
        
        if !database.executeStatements(createTableSQL) {
            print("테이블 생성 실패: \(database.lastError())")
        }
    }
    
    func loadCategories() {
        guard ensureDatabaseOpen(), let database = database else {
            print("데이터베이스 열기 실패")
            return
        }
        
        let querySQL = "SELECT categoryID, categoryName FROM Categories ORDER BY categoryID"
        
        do {
            let resultSet = try database.executeQuery(querySQL, values: nil)
            var loadedCategories: [Category] = []
            
            while resultSet.next() {
                let id = Int(resultSet.int(forColumn: "categoryID"))
                let name = resultSet.string(forColumn: "categoryName") ?? ""
                
                let category = Category(id: id, name: name)
                loadedCategories.append(category)
            }
            
            resultSet.close()
            categories = loadedCategories
        } catch {
            print("데이터 로드 실패: \(error)")
            categories = []
        }
    }
    
    func addCategory(name: String) -> Int? {
        guard ensureDatabaseOpen(), let database = database else {
            print("데이터베이스 열기 실패")
            return nil
        }
        
        let insertSQL = "INSERT INTO Categories (categoryName) VALUES (?)"
        
        do {
            try database.executeUpdate(insertSQL, values: [name])
            
            let lastInsertRowId = database.lastInsertRowId()
            let newID = Int(lastInsertRowId)
            loadCategories()
            return newID
        } catch {
            print("카테고리 추가 실패: \(error)")
            return nil
        }
    }
    
    func deleteCategory(id: Int) -> Bool {
        guard ensureDatabaseOpen(), let database = database else {
            print("데이터베이스 열기 실패")
            return false
        }
        
        let deleteSQL = "DELETE FROM Categories WHERE categoryID = ?"
        
        do {
            try database.executeUpdate(deleteSQL, values: [id])
            loadCategories()
            return true
        } catch {
            print("카테고리 삭제 실패: \(error)")
            return false
        }
    }
    
    func updateCategory(id: Int, name: String) -> Bool {
        guard ensureDatabaseOpen(), let database = database else {
            print("데이터베이스 열기 실패")
            return false
        }
        
        let updateSQL = "UPDATE Categories SET categoryName = ? WHERE categoryID = ?"
        
        do {
            try database.executeUpdate(updateSQL, values: [name, id])
            loadCategories()
            return true
        } catch {
            print("카테고리 수정 실패: \(error)")
            return false
        }
    }
}

