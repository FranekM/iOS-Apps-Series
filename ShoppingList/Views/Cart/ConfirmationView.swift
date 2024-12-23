//
//  CofirmationView.swift
//  ShoppingList
//
//  Created by user251348 on 12/10/24.
//

import SwiftUI

struct ConfirmationView: View {
    @EnvironmentObject var cart: CartSharedState
    @Environment(\.presentationMode) var presentationMode
    
    @State private var customerName: String = ""
    @State private var showError: Bool = false
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Products")) {
                    ForEach(cart.entries) { entry in
                        HStack {
                            Text(entry.product.name ?? "unknown product")
                            Spacer()
                            Text("x " + String(entry.quantity))
                        }
                    }
                }
                Section(header: Text("Customer info")) {
                    TextField("Name", text: $customerName)
                        .onChange(of: customerName) { oldValue, newValue in
                            showError = newValue.isEmpty
                        }
                    if showError {
                        Text("Name is required")
                            .foregroundColor(.red)
                    }
                }
                Section {
                    Button(action: {
                        if customerName.isEmpty {
                            showError = true
                        } else {
                            presentationMode.wrappedValue.dismiss()
                            WebRequests.shared.postOrderFromCart(cartEntries: cart.entries, customerName: customerName)
                            cart.entries.removeAll()
                        }
                    }) {
                        Label("Order", systemImage: "cart")
                    } .foregroundColor(.blue)
                }
            }   .navigationTitle("Order Confirmation")
                .toolbar {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button(action: {
                            presentationMode.wrappedValue.dismiss()
                        }) {
                            Image(systemName: "xmark")
                                .foregroundColor(.red)
                        }
                    }
                }
        }
    }
}

