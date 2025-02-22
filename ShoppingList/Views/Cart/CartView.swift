//
//  CartView.swift
//  ShoppingList
//
//  Created by user251348 on 12/9/24.
//

import SwiftUI

struct CartView: View {
    @EnvironmentObject var cart: CartSharedState
    @State private var isSheetPresent: Bool = false
    
    var body: some View {
        VStack {
            Text("Your cart")
                .font(.title)
                .padding()
            List {
                if (cart.entries.count > 0) {
                    ForEach($cart.entries) { $entry in
                        HStack {
                            Text(entry.product.name ?? "unknown product")
                            Spacer()
                            Stepper("\(entry.quantity)", value: $entry.quantity, in: 1...Int(entry.product.quantity))
                                .frame(width: 130)
                        }
                        .padding()
                        .swipeActions(edge: .leading,
                                      allowsFullSwipe: true) {
                            Button(role: .destructive, action: {
                                cart.entries.removeAll(where: { $0.id == entry.id })
                            },label: {
                                Label("Delete", systemImage: "trash")
                            })
                            .tint(.red)
                        }
                    }
                } else {
                    HStack {
                        Spacer()
                        Text("Your cart is empty")
                        Spacer()
                    }
                }
            }
            
            Text("Total price: " + String(cart.getTotalPrice()))
                .padding()
            
            HStack {
                Spacer()
                Button(action: { cart.entries.removeAll() }) {
                    Label("Clear", systemImage: "trash")
                } .foregroundColor(.red)
                    .padding()
                Spacer()
                Button(action: { isSheetPresent.toggle()}) {
                    Label("Order", systemImage: "cart")
                } .foregroundColor(.blue)
                    .padding()
                Spacer()
            }
            .padding()
            .sheet(isPresented: $isSheetPresent) {
                ConfirmationView()
            }
        }
    }
}
