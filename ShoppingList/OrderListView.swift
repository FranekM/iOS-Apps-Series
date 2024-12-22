//
//  OrdersView.swift
//  ShoppingList
//
//  Created by user251348 on 12/22/24.
//

import SwiftUI

struct OrderListView : View {

    @FetchRequest (
        entity: Order.entity(),
        sortDescriptors: [NSSortDescriptor(keyPath: \Order.orderData, ascending: true)]
    ) private var orders: FetchedResults<Order>

    
    var body : some View {
        VStack {
            NavigationStack {
                List {
                    ForEach(orders) { order in
                        NavigationLink(destination: OrderDetailView(order: order)) {
                            Text(order.customerName ?? "customer unknown")
                        }
                    }
                }
            }
        }
    }
    
}
