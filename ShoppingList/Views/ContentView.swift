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
    
    func getTotalPrice() -> Float {
        return entries.reduce(0) { (result, cartEntry) -> Float in
            return result + (cartEntry.product.price * Float(cartEntry.quantity))
        }
    }
}

class BoughtSharedState: ObservableObject {
    @Published var entries: [CartEntryTemp] = []
}

struct ContentView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @StateObject private var cart = CartSharedState()
    @StateObject private var bought = BoughtSharedState()
    @State private var isLoggedIn: Bool = true

    var body: some View {
        if isLoggedIn {
            TabView {
                CategoryListView()
                    .tabItem {
                        Label("Search products", systemImage: "magnifyingglass")
                    }
                CartView()
                    .tabItem {
                        Label("Your cart", systemImage: "cart")
                    }
                BoughtList()
                    .tabItem {
                        Label("Bounght items", systemImage: "checkmark.circle.fill")
                    }
                OrderListView()
                    .tabItem {
                        Label("Orders list", systemImage: "square.and.arrow.down.on.square")
                    }
            }
            .environmentObject(cart)
            .environmentObject(bought)
        } else {
            LoginView(isLoggedIn: $isLoggedIn)
        }
    }
}

//#Preview {
//    let persistenceController = PersistenceController.shared
//    return ContentView()
//        .environment(\.managedObjectContext, persistenceController.container.viewContext)
//}
