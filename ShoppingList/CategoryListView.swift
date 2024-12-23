//
//  CategoryView.swift
//  ShoppingList
//
//  Created by user251348 on 12/9/24.
//

import SwiftUI

struct CategoryListView: View {
    @EnvironmentObject var cart: CartSharedState
    
    @FetchRequest(
        entity: Category.entity(),
        sortDescriptors: [NSSortDescriptor(keyPath: \Category.name, ascending: true)]
    ) private var categories: FetchedResults<Category>
    
    var body: some View {
        if (categories.count == 0) {
            LoadingView()
        } else {
            VStack {
                Text("Search products")
                    .font(.title)
                    .padding()
                NavigationStack {
                    List {
                        ForEach(categories) { cat in
                            NavigationLink(destination: ProductsListView(category: cat)) {
                                Text(cat.name ?? "Unknown Category")
                            }
                        }
                    }
                }
            }
        }
    }
}
