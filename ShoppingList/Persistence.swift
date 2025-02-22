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
    
    
    func updateCoreDataOrder(with entities: [OrderJSON]) {
        let context = container.viewContext
        
        do {
            let existingOrders = try context.fetch(Order.fetchRequest())
            let existingEntries = try context.fetch(OrderEntry.fetchRequest())
            let existingStatuses = try context.fetch(OrderStatus.fetchRequest())
            
            let products = try context.fetch(Product.fetchRequest())
            
            let orders = entities
            let entries = orders.flatMap { $0.orderEntries }
            let statuses = orders.flatMap { $0.statusHistory }
            
            var orderMap = Dictionary(uniqueKeysWithValues: existingOrders.map { ($0.id ?? UUID(), $0) })
            var entryMap = Dictionary(uniqueKeysWithValues: existingEntries.map { ($0.id ?? UUID(),  $0) })
            var statusMap = Dictionary(uniqueKeysWithValues: existingStatuses.map { ($0.id ?? UUID(), $0) })
            
            var orderForEntry: Dictionary<UUID, Order> = Dictionary()
            var orderForStatus: Dictionary<UUID, Order> = Dictionary()
            
            for order in orders {
                if let existingOrder = orderMap[order.id] {
                    existingOrder.customerName = order.customerName
                    existingOrder.orderDate = order.orderDate
                    for entry in order.orderEntries {
                        orderForEntry[entry.id] = existingOrder
                    }
                    for status in order.statusHistory {
                        orderForStatus[status.id] = existingOrder
                    }
                    orderMap.removeValue(forKey: order.id)
                } else {
                    let newOrder = Order(context: context)
                    newOrder.id = order.id
                    newOrder.customerName = order.customerName
                    newOrder.orderDate = order.orderDate
                    for entry in order.orderEntries {
                        orderForEntry[entry.id] = newOrder
                    }
                    for status in order.statusHistory {
                        orderForStatus[status.id] = newOrder
                    }
                }
            }
            
            for (_, entry) in orderMap {
                context.delete(entry)
            }
            
            for entry in entries {
                var product: Product
                if let prod = products.filter({ $0.id == entry.productId }).first {
                    product = prod
                } else {
                    product = Product(context: context)
                    product.id = UUID()
                    product.name = "unknown product"
                }
                if let existingEntry = entryMap[entry.id] {
                    existingEntry.quantity = Int32(entry.quantity)
                    existingEntry.product = product
                    existingEntry.order = orderForEntry[entry.id]
                    entryMap.removeValue(forKey: entry.id)
                } else {
                    let newEntry = OrderEntry(context: context)
                    newEntry.id = entry.id
                    newEntry.quantity = Int32(entry.quantity)
                    newEntry.order = orderForEntry[entry.id]
                    newEntry.product = product
                }
            }
            
            for (_, entry) in entryMap {
                context.delete(entry)
            }
            
            for status in statuses {
                if let existingStatus = statusMap[status.id] {
                    existingStatus.date = status.date
                    existingStatus.status = status.status.rawValue
                    existingStatus.order = orderForStatus[status.id]
                    statusMap.removeValue(forKey: status.id)
                } else {
                    let newStatus = OrderStatus(context: context)
                    newStatus.id = status.id
                    newStatus.date = status.date
                    newStatus.status = status.status.rawValue
                    newStatus.order = orderForStatus[status.id]
                }
            }
            
            for (_, entry) in statusMap {
                context.delete(entry)
            }
            try container.viewContext.save()
            
        } catch {
            let nsError = error as NSError
            fatalError("Unresolved error \(nsError), \(nsError.userInfo)")
        }

    }
    
    func updateCoreDataCategory(with entities: [CategoryJSON]) {
        let context = container.viewContext
    
        do {
            let existingCategories = try context.fetch(Category.fetchRequest())
            let existingProducts = try context.fetch(Product.fetchRequest())
            let existingSpecificationEntries = try context.fetch(SpecificationEntry.fetchRequest())
            
            let categories = entities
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
                    existingPorduct.price = product.price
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
                    newProduct.price = product.price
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
            
            try container.viewContext.save()
            
        } catch {
            let nsError = error as NSError
            fatalError("Unresolved error \(nsError), \(nsError.userInfo)")
        }
        
    }
    
}
