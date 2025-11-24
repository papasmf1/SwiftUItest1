import Foundation
import Combine
import FMDB

class ProductDataStore: ObservableObject {
    static let shared = ProductDataStore()
    
    private let databaseName = "products.db"
    private var database: FMDatabase?
    
    @Published var products: [Product] = []
    
    private init() {
        initializeDatabase()
        loadProducts()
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
        
        // Products 테이블 생성
        let createTableSQL = """
        CREATE TABLE IF NOT EXISTS Products (
            prodID INTEGER PRIMARY KEY AUTOINCREMENT,
            prodName TEXT NOT NULL,
            prodPrice REAL NOT NULL,
            categoryID INTEGER
        )
        """
        
        if !database.executeStatements(createTableSQL) {
            print("테이블 생성 실패: \(database.lastError())")
        } else {
            // 기존 테이블에 categoryID 컬럼이 없으면 추가 (마이그레이션)
            addCategoryIDColumnIfNeeded()
        }
    }
    
    private func addCategoryIDColumnIfNeeded() {
        guard let database = database else { return }
        
        // 컬럼 존재 여부 확인
        let checkColumnSQL = "PRAGMA table_info(Products)"
        
        do {
            let resultSet = try database.executeQuery(checkColumnSQL, values: nil)
            var hasCategoryID = false
            
            while resultSet.next() {
                let columnName = resultSet.string(forColumn: "name") ?? ""
                if columnName == "categoryID" {
                    hasCategoryID = true
                    break
                }
            }
            
            resultSet.close()
            
            // categoryID 컬럼이 없으면 추가
            if !hasCategoryID {
                let alterTableSQL = "ALTER TABLE Products ADD COLUMN categoryID INTEGER"
                if !database.executeStatements(alterTableSQL) {
                    print("컬럼 추가 실패: \(database.lastError())")
                }
            }
        } catch {
            print("컬럼 확인 실패: \(error)")
        }
    }
    
    func loadProducts() {
        guard ensureDatabaseOpen(), let database = database else {
            print("데이터베이스 열기 실패")
            return
        }
        
        let querySQL = "SELECT prodID, prodName, prodPrice, categoryID FROM Products ORDER BY prodID"
        
        do {
            let resultSet = try database.executeQuery(querySQL, values: nil)
            var loadedProducts: [Product] = []
            
            while resultSet.next() {
                let id = Int(resultSet.int(forColumn: "prodID"))
                let name = resultSet.string(forColumn: "prodName") ?? ""
                let price = Decimal(resultSet.double(forColumn: "prodPrice"))
                
                // categoryID가 NULL인지 확인
                let categoryIDValue = resultSet.object(forColumn: "categoryID")
                let categoryID: Int? = (categoryIDValue is NSNull) ? nil : Int(resultSet.int(forColumn: "categoryID"))
                
                let product = Product(id: id, name: name, price: price, categoryID: categoryID)
                loadedProducts.append(product)
            }
            
            resultSet.close()
            products = loadedProducts
        } catch {
            print("데이터 로드 실패: \(error)")
            products = []
        }
    }
    
    func addProduct(name: String, price: Decimal, categoryID: Int? = nil) -> Int? {
        guard ensureDatabaseOpen(), let database = database else {
            print("데이터베이스 열기 실패")
            return nil
        }
        
        let insertSQL = "INSERT INTO Products (prodName, prodPrice, categoryID) VALUES (?, ?, ?)"
        
        do {
            let priceValue = NSDecimalNumber(decimal: price).doubleValue
            let categoryIDValue: Any = categoryID ?? NSNull()
            try database.executeUpdate(insertSQL, values: [name, priceValue, categoryIDValue])
            
            let lastInsertRowId = database.lastInsertRowId()
            let newID = Int(lastInsertRowId)
            loadProducts()
            return newID
        } catch {
            print("제품 추가 실패: \(error)")
            return nil
        }
    }
    
    func deleteProduct(id: Int) -> Bool {
        guard ensureDatabaseOpen(), let database = database else {
            print("데이터베이스 열기 실패")
            return false
        }
        
        let deleteSQL = "DELETE FROM Products WHERE prodID = ?"
        
        do {
            try database.executeUpdate(deleteSQL, values: [id])
            loadProducts()
            return true
        } catch {
            print("제품 삭제 실패: \(error)")
            return false
        }
    }
    
    func updateProduct(id: Int, name: String, price: Decimal, categoryID: Int? = nil) -> Bool {
        guard ensureDatabaseOpen(), let database = database else {
            print("데이터베이스 열기 실패")
            return false
        }
        
        let updateSQL = "UPDATE Products SET prodName = ?, prodPrice = ?, categoryID = ? WHERE prodID = ?"
        
        do {
            let priceValue = NSDecimalNumber(decimal: price).doubleValue
            let categoryIDValue: Any = categoryID ?? NSNull()
            try database.executeUpdate(updateSQL, values: [name, priceValue, categoryIDValue, id])
            loadProducts()
            return true
        } catch {
            print("제품 수정 실패: \(error)")
            return false
        }
    }
}


