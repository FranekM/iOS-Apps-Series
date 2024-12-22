//
//  ContentView.swift
//  ShoppingList
//
//  Created by user251348 on 11/28/24.
//

import SwiftUI
import CoreData

struct CartEntry : Identifiable {
    var id = UUID()
    var product: Product
    var quantityOrdered: Int
}

class CartSharedState: ObservableObject {
    @Published var entries: [CartEntry] = []
}

struct ContentView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @StateObject private var cart = CartSharedState()

    var body: some View { 
        TabView {
            CategoryListView()
                .tabItem {
                    Label("Search products", systemImage: "magnifyingglass")
                }
            CartView()
                .tabItem {
                    Label("Your cart", systemImage: "cart")
                }
            OrderListView()
                .tabItem {
                    Label("Orders list", systemImage: "square.and.arrow.down.on.square")
                }
        }
        .environmentObject(cart)
    }
    
    init() {
        let persistenceController = PersistenceController.shared
        persistenceController.fetchData(
            apiEnpoint: "/products",
            type: [CategoryJSON].self,
            updateMethod: { entries in
                persistenceController.updateCoreDataCategory(with: entries)
        })
        persistenceController.fetchData(
            apiEnpoint: "/orders",
            type: [OrderJSON].self,
            updateMethod: { entries in
                persistenceController.updateCoreDataOrder(with: entries)
        })
    }
    
}

#Preview {
    let persistenceController = PersistenceController.shared
    persistenceController.fetchData(
        apiEnpoint: "/products",
        type: [CategoryJSON].self,
        updateMethod: { entries in
            persistenceController.updateCoreDataCategory(with: entries)
    })
    return ContentView()
        .environment(\.managedObjectContext, persistenceController.container.viewContext)
}
