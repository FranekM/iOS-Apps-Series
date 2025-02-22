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
    @State private var paymentCompleted: Bool = false
    
    var body: some View {
        if !paymentCompleted {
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
                    
                    Section(header: Text("Total price")) {
                        Text(String(cart.getTotalPrice()))
                    }
                    
                    Section(header: Text("Customer info")) {
                        TextField("Name", text: $customerName)
                            .onChange(of: customerName) { oldValue, newValue in
                                showError = newValue.isEmpty
                            }
                        if customerName.isEmpty {
                            Text("Name is required")
                                .foregroundColor(.red)
                        }
                    }
                    Section {
                        
                        if !customerName.isEmpty {
                            NavigationLink(destination: PaymentView(customerName: $customerName, paymentCompleted: $paymentCompleted)) {
                                Label("Order & Pay", systemImage: "cart")
                            }
                            .foregroundColor(.blue)
                        } else {
                            Button(action: {}) {
                                Label("Order & Pay", systemImage: "cart")
                            }
                            .foregroundColor(.blue)
                            .disabled(true)
                        }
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
        } else {
            Text("Payment completed. Thank you")
            Button(action: {
                presentationMode.wrappedValue.dismiss()
            }){
                Text("OK")
            }
        }
    }
}

