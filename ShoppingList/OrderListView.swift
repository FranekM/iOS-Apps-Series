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
        sortDescriptors: [NSSortDescriptor(keyPath: \Order.orderDate, ascending: true)]
    ) private var orders: FetchedResults<Order>

    
    var body : some View {
        VStack {
            NavigationStack {
                Text("Orders list:")
                    .font(.title)
                    .padding()
                List {
                    ForEach(orders) { order in
                        NavigationLink(destination: OrderDetailView(order: order)) {
                            let dateAsText: String = order.orderDate?.formatted() ?? "unknownDate"
                            let customerName: String = order.customerName ?? "unknown customer"
                            Text(dateAsText + " for " + customerName)
                                .multilineTextAlignment(.leading)
                                .padding()
                        }
                    }
                }
            }
        }
    }
    
}

#Preview {
    let persistenceController = PersistenceController.shared
    return OrderListView()
        .environment(\.managedObjectContext, persistenceController.container.viewContext)
}
