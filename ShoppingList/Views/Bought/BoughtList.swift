//
//  BoughtList.swift
//  ShoppingList
//
//  Created by user271005 on 2/22/25.
//

import SwiftUI

struct BoughtList: View {
    @EnvironmentObject var bought: BoughtSharedState
    
    var body : some View {
        VStack {
            NavigationStack {
                Text("Recnetly bought products:")
                    .font(.title)
                    .padding()
                List {
                    if (bought.entries.count <= 0) {
                        HStack {
                            Spacer()
                            Text("There are no products bought")
                            Spacer()
                        }
                    } else {
                        ForEach(bought.entries) { entry in
                            Text((entry.product.name ?? "uknown product name") + " x" + String(entry.quantity))
                        }
                    }
                }
            }
        }
    }
}
