//
//  ContentView.swift
//  ShoppingList
//
//  Created by user251348 on 11/28/24.
//

import SwiftUI
import CoreData

class CartSharedState: ObservableObject {
    @Published var entries: [CartEntryTemp] = []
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
    
}

//#Preview {
//    let persistenceController = PersistenceController.shared
//    return ContentView()
//        .environment(\.managedObjectContext, persistenceController.container.viewContext)
//}
