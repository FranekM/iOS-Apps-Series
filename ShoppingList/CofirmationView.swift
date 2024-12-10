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
    
    var body: some View {
        VStack {
            Text("Order Confirmation")
                .font(.title)
                .padding()
            Text("Please, check your order:")
            
            List {
                ForEach(cart.entries) { entry in
                    HStack {
                        Text(entry.product.name ?? "unknown product")
                        Spacer()
                        Text(String(entry.quantityOrdered))
                    }
                }
            }
            
            HStack {
                Button(action: {
                    presentationMode.wrappedValue.dismiss()
                }) {
                    Text("Back to cart")
                        .padding()
                        .background(Color.orange)
                        .foregroundColor(.white)
                        .cornerRadius(8)
                }
                Button(action: {
                    presentationMode.wrappedValue.dismiss()
                    cart.entries.removeAll()
                }) {
                    Text("Confirm order")
                        .padding()
                        .background(Color.green)
                        .foregroundColor(.white)
                        .cornerRadius(8)
                }
            }
        }
    }
}

