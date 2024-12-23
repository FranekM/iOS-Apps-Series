//
//  OrderView.swift
//  ShoppingList
//
//  Created by user251348 on 12/22/24.
//

import SwiftUI
import CoreData

struct OrderDetailView : View {
    let order: Order
    
    private var statusesFetchedRequest: FetchRequest<OrderStatus>
    private var statuses: FetchedResults<OrderStatus> {
        statusesFetchedRequest.wrappedValue
    }
    
    private var entriesFetchedRequest: FetchRequest<OrderEntry>
    private var entries: FetchedResults<OrderEntry> {
        entriesFetchedRequest.wrappedValue
    }
    
    init(order: Order) {
        self.order = order
        statusesFetchedRequest = FetchRequest(
            entity: OrderStatus.entity(),
            sortDescriptors: [NSSortDescriptor(keyPath: \OrderStatus.status, ascending: true)],
            predicate: NSPredicate(format: "order.id == %@", order.id! as CVarArg)
        )
        entriesFetchedRequest = FetchRequest(
            entity: OrderEntry.entity(),
            sortDescriptors: [NSSortDescriptor(keyPath: \OrderEntry.id, ascending: true)],
            predicate: NSPredicate(format: "order.id == %@", order.id! as CVarArg)
        )
    }
    
    var body : some View {
        VStack {
            VStack {
                Text("Order details")
                    .font(.title)
                    .padding()
                HStack {
                    Text("Customer name: " + (order.customerName ?? "unknown customer"))
                        .padding(.top, 4)
                        .padding(.bottom, 4)
                    Spacer()
                }
                HStack {
                    Text("Order placed: " + (order.orderDate?.formatted() ?? "unknown date"))
                        .padding(.top, 4)
                        .padding(.bottom, 4)
                    Spacer()
                }
            }
            VStack {
                HStack {
                    Text("Ordered products:")
                        .multilineTextAlignment(.leading)
                        .padding()
                    Spacer()
                }
                List {
                    ForEach(entries) { entry in
                        let quantity: String = String(entry.quantity)
                        let name: String = entry.product?.name ?? "unknown product"
                        Text(quantity + " x " + name)
                    }
                }
            }
            VStack {
                HStack {
                    Text("Order status history:")
                        .multilineTextAlignment(.leading)
                        .padding()
                    Spacer()
                }
                List {
                    ForEach(statuses) { status in
                        let statusString: String = status.status ?? "unknown status"
                        let dateAsString: String = status.date?.formatted() ?? "unknown date"
                        Text(dateAsString + " @ " + statusString)
                    }
                }
            }
        }
    }
    
    
}
