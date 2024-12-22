//
//  Persistence.swift
//  ShoppingList
//
//  Created by user251348 on 11/28/24.
//

import CoreData

struct PersistenceController {
    static let shared = PersistenceController()

    static let preview = PersistenceController(inMemory: true)

    let container: NSPersistentContainer
    

    init(inMemory: Bool = false) {
        container = NSPersistentContainer(name: "ShoppingList")
        if inMemory {
            container.persistentStoreDescriptions.first!.url = URL(fileURLWithPath: "/dev/null")
        }
        container.loadPersistentStores(completionHandler: { (storeDescription, error) in
            if let error = error as NSError? {
                fatalError("Unresolved error \(error), \(error.userInfo)")
            }
        })
        container.viewContext.automaticallyMergesChangesFromParent = true
    }
    
    
    func fetchData<T: Decodable>(apiEnpoint: String, type: T.Type, updateMethod: @escaping (T) -> Void) -> Void {
        
        guard let url = URL(string: "https://YOUR-SUBDOMAIN.ngrok-free.app" + apiEnpoint) else {
            fatalError("Invalid URL")
        }
        
        let task = URLSession.shared.dataTask(with: url) { data, response, error in
            
            if let error = error {
                DispatchQueue.main.async { fatalError(error.localizedDescription) }
            }
            
            guard let data = data else {
                DispatchQueue.main.async { fatalError("No data received") }
                return
            }
            
            if let dataString = String(data: data, encoding: .utf8) {
                print(dataString)
            } else {
                print("Unalbe to convert data to string")
            }
            
            do {
                let decodedEntries = try JSONDecoder().decode(type, from: data)
                DispatchQueue.main.async { updateMethod(decodedEntries) }
            } catch {
                fatalError("Error loading or parsing JSON: \(error)")
            }
            
        }
        
        task.resume()
        
    }
    
    func updateCoreDataOrder(with entries: [OrderJSON]) {
        
    }
    
    func updateCoreDataCategory(with entries: [CategoryJSON]) {
        
        let context = container.viewContext
    
        do {
            let existingCategories = try context.fetch(Category.fetchRequest())
            let existingProducts = try context.fetch(Product.fetchRequest())
            let existingSpecificationEntries = try context.fetch(SpecificationEntry.fetchRequest())
            
            let categories = entries
            let products = categories.flatMap { $0.products }
            let speciticationEntries = products.flatMap { $0.specificationEntries }
            
            var categoryMap = Dictionary(uniqueKeysWithValues: existingCategories.map { ($0.id ?? UUID(), $0) })
            var productMap = Dictionary(uniqueKeysWithValues: existingProducts.map { ($0.id ?? UUID(), $0) })
            var specificationEntryMap = Dictionary(uniqueKeysWithValues: existingSpecificationEntries.map { ($0.id ?? UUID(), $0)})
                    
            var categoryForProduct: Dictionary<UUID, Category> = Dictionary()
            var productForSE: Dictionary<UUID, Product> = Dictionary()
            
            for category in categories {
                if let existingCategory = categoryMap[category.id] {
                    existingCategory.name = category.name
                    for product in category.products {
                        categoryForProduct[product.id] = existingCategory
                    }
                    categoryMap.removeValue(forKey: category.id)
                } else {
                    let newCategory = Category(context: context)
                    newCategory.id = category.id
                    newCategory.name = category.name
                    for product in category.products {
                        categoryForProduct[product.id] = newCategory
                    }
                }
            }
            
            for (_, entry) in categoryMap {
                context.delete(entry)
            }
            
            for product in products {
                if let existingPorduct = productMap[product.id] {
                    existingPorduct.name = product.name
                    existingPorduct.desc = product.desc
                    existingPorduct.isAvailable = product.isAvailable
                    existingPorduct.quantity = product.quantity
                    existingPorduct.category = categoryForProduct[product.id]
                    for se in product.specificationEntries {
                        productForSE[se.id] = existingPorduct
                    }
                    productMap.removeValue(forKey: product.id)
                } else {
                    let newProduct = Product(context: context)
                    newProduct.id = product.id
                    newProduct.name = product.name
                    newProduct.desc = product.desc
                    newProduct.isAvailable = product.isAvailable
                    newProduct.quantity = product.quantity
                    newProduct.category = categoryForProduct[product.id]
                    for se in product.specificationEntries {
                        productForSE[se.id] = newProduct
                    }
                }
            }
            
            for (_, entry) in productMap {
                context.delete(entry)
            }
            
            for se in speciticationEntries {
                if let existingSE = specificationEntryMap[se.id]  {
                    existingSE.key = se.key
                    existingSE.value = se.value
                    existingSE.product = productForSE[se.id]
                    specificationEntryMap.removeValue(forKey: se.id)
                } else {
                    let newSE = SpecificationEntry(context: context)
                    newSE.id = se.id
                    newSE.key = se.key
                    newSE.value = se.value
                    newSE.product = productForSE[se.id]
                }
            }
            
            for (_, entry) in specificationEntryMap {
                context.delete(entry)
            }
            
        } catch {
            fatalError("Cannot fetch existing entries")
        }
        
        do {
            try container.viewContext.save()
        } catch {
            let nsError = error as NSError
            fatalError("Unresolved error \(nsError), \(nsError.userInfo)")
        }
        
    }
    
}
