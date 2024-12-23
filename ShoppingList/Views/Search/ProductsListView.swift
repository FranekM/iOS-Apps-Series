//
//  ProductsListView.swift
//  ShoppingList
//
//  Created by user251348 on 12/9/24.
//

import SwiftUI

struct ProductsListView: View {
    let category: Category
    @EnvironmentObject var cart: CartSharedState
    @State var isAddProductVisible: Bool = false
    
    private var productsFetchRequest: FetchRequest<Product>
    private var products: FetchedResults<Product> {
        productsFetchRequest.wrappedValue
    }
    
    init(category: Category) {
        self.category = category
        productsFetchRequest = FetchRequest(
            entity: Product.entity(),
            sortDescriptors: [NSSortDescriptor(keyPath: \Product.name, ascending: true)],
            predicate: NSPredicate(format: "category.id == %@", category.id! as CVarArg)
        )
    }
    
    var body: some View {
        List {
            ForEach(products.filter { $0.category == category }) { prod in
                NavigationLink(destination: ProductDetailView(product: prod)) {
                    Text(prod.name ?? "Unknown Product")
                }
            }
            HStack {
                Button(action: {
                    isAddProductVisible.toggle()
                }) {
                    Label("add new product", systemImage: "plus")
                }
            }.sheet(isPresented: $isAddProductVisible, content: {
                AddProductView(category: category, isAddProductVisible: $isAddProductVisible)
            })
        }
    }
}
