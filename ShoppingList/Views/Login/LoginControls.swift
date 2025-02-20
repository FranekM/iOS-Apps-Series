//
//  LoginControls.swift
//  ShoppingList
//
//  Created by user271005 on 2/20/25.
//

import SwiftUI

struct ConditionalErrorText: View {
    
    @Binding var error: String?
    
    var body: some View {
        if let text = error {
            Text(text)
                .foregroundColor(.red)
                .font(.caption)
                .padding(.bottom, 10)
        }
    }
    
}

struct ActionButton: View {
    
    var text: String
    var action: () -> Void
    var bgColor: Color
    var ndColor: Color = Color.white
    var borderWidth: CGFloat = 0.0
    
    var body: some View {
        Button(action: action) {
            Text(text)
                .foregroundColor(ndColor)
                .padding()
                .frame(width: 300, height: 50)
                .background(bgColor)
                .cornerRadius(15.0)
        }
        .overlay(
            RoundedRectangle(cornerRadius: 15)
                .stroke(ndColor, lineWidth: borderWidth)
            )
        .padding()
        
    }
    
}
