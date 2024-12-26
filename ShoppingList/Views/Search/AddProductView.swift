//
//  AddProductView.swift
//  ShoppingList
//
//  Created by user251348 on 12/23/24.
//

import SwiftUI

struct AddProductView : View {
    var category: Category
    @State private var product: ProductTemp = ProductTemp()
    @State private var isLoading: Bool = false
    @State private var isClearing: Bool = false
    @Binding var isAddProductVisible: Bool
    
    var body : some View {
        ZStack {
            NavigationView {
                Form {
                    Section(header: Text("Product Details")) {
                        TextField("Name", text: $product.name)
                        TextField("Description", text: $product.desc)
                    }
                    Section(header: Text("Availability")){
                        Toggle("Available", isOn: $product.isAvailable)
                    }
                    Section(header: Text("Quantity")) {
                        Stepper(value: $product.quantity, in: 0...Int32.max, step: 1) {
                            Text("Quantity: \(product.quantity)")
                        }
                    }
                    Section(header: Text("Specifications")) {
                        if !isClearing {
                            ForEach($product.specifications) { $spec in
                                HStack {
                                    TextField("key", text: $spec.key)
                                    TextField("value", text: $spec.value)
                                }
                            }.onDelete { indices in
                                for index in indices {
                                    if product.specifications.indices.contains(index) {
                                        product.specifications.remove(at: index)
                                    }
                                }
                            }
                        }
                        Button(action: {
                            product.specifications.append(SpecificationEntryTemp())
                        }) {
                            Label("Add Specification", systemImage: "plus")
                        }
                    }
                    Section {
                        Button(action: postProduct) {
                            Label("Post new product", systemImage: "paperplane")
                        } .foregroundColor(.blue)
                        Button(action: clearForm) {
                            Label("Clear form", systemImage: "trash")
                        } .foregroundColor(.red)
                    }
                }   .navigationTitle("New Product")
                    .toolbar { EditButton() }
                    .toolbar {
                        ToolbarItem(placement: .navigationBarTrailing) {
                            Button(action: {
                                isAddProductVisible = false
                            }) {
                                Image(systemName: "xmark")
                                    .foregroundColor(.red)
                            }
                        }
                    }
            }
            
            if isLoading {
                Color.black
                    .opacity(0.4)
                    .edgesIgnoringSafeArea(.all)
                ProgressView("Posting product to server...")
                    .padding()
                    .background(Color.white)
                    .cornerRadius(10)
            }
        }
    }
    
    func postProduct() {
        isLoading = true
        isClearing = true
        DispatchQueue.global().asyncAfter(deadline: .now() + 2) {
            WebRequests.shared.postProduct(
                product: product,
                categoryId: category.id!,
                doAfter: {
                    DispatchQueue.main.async {
                        clearForm()
                        isLoading = false
                    }
                }
            )
        }
    }
    
    func clearForm() {
        isClearing = true
        product.id = UUID()
        product.name = ""
        product.quantity = 0
        product.desc = ""
        product.isAvailable = false
        product.specifications.removeAll()
        isClearing = false
    }
    
}
