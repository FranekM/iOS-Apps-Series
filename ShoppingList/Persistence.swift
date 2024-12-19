//
//  Persistence.swift
//  ShoppingList
//
//  Created by user251348 on 11/28/24.
//

import CoreData

struct PersistenceController {
    static let shared = PersistenceController()

    static var preview: PersistenceController = {
        let result = PersistenceController(inMemory: true)
        let viewContext = result.container.viewContext

        /* data.json schema:
        let data: [String : [String : [String : Any]]] = [
            "category": [
                "product" : [
                    "isAvailable": true,
                    "quantity": 100,
                    "desc": default_desc,
                    "specification": [
                        "key": "value"
                    ]
                ]
            ]
        ]
        */
        
        print("Attempt to get from https://localhost:3000/data")
        
        var errorMsg : String = ""
        
        guard let url = URL(string: "https://localhost:3000/data") else {
            fatalError("Invalid URL")
        }
        
        let task = URLSession.shared.dataTask(with: url) { data, response, error in
            print("Hello")
            
            if let error = error {
                DispatchQueue.main.async {
                    print(error.localizedDescription)
                }
            }
            
            guard let data = data else {
                DispatchQueue.main.async {
                    print("No data received")
                }
                return
            }
            
            do {
                if let jsonObject = try JSONSerialization.jsonObject(with: data, options: []) as? [String: [String: [String: Any]]] {
                    print("json donwloaded and read succefully")
                    
                    for (catKey, catVal) in jsonObject {
                        let cat_entity = Category(context: viewContext)
                        cat_entity.id = UUID()
                        cat_entity.name = catKey
                        for (prodKey, prodVal) in catVal {
                            let prod_entity = Product(context: viewContext)
                            prod_entity.id = UUID()
                            prod_entity.name = prodKey
                            prod_entity.category = cat_entity
                            prod_entity.desc = prodVal["desc"] as? String
                            prod_entity.quantity = Int32(prodVal["quantity"] as! Int)
                            prod_entity.isAvailable = prodVal["isAvailable"] as! Bool
                            for (key, val) in prodVal["specification"] as! [String: String] {
                                let spec_entity = SpecificationEntry(context: viewContext)
                                spec_entity.id = UUID()
                                spec_entity.key = key
                                spec_entity.value = val
                                spec_entity.product = prod_entity
                            }
                        }
                    }
                   
                    do {
                        try viewContext.save()
                    } catch {
                        let nsError = error as NSError
                        fatalError("Unresolved error \(nsError), \(nsError.userInfo)")
                    }
                    
                }
            } catch {
                print("Error loading or parsing JSON: \(error)")
            }
            
            
        }
        
        task.resume()
        
        return result
    }()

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
}
