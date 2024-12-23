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
                    if (orders.count <= 0) {
                        HStack {
                            Spacer()
                            Text("There is no orders")
                            Spacer()
                        }
                    } else {
                        ForEach(orders) { order in
                            NavigationLink(destination: OrderDetailView(order: order)) {
                                let dateAsText: String = order.orderDate?.formatted() ?? "unknownDate"
                                let customerName: String = order.customerName ?? "unknown customer"
                                Text(dateAsText + " for " + customerName)
                            }
                        }
                    }
                }
                Button(action: { WebRequests.shared.downloadAndSave() }) {
                    Label("Refresh", systemImage: "arrow.clockwise")
                }
                .foregroundColor(Color.green)
                .padding()

            }
        }
    }
    
}

//#Preview {
//    let persistenceController = PersistenceController.shared
//    return OrderListView()
//        .environment(\.managedObjectContext, persistenceController.container.viewContext)
//}
