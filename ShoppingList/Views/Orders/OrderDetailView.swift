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
            sortDescriptors: [NSSortDescriptor(keyPath: \OrderStatus.date, ascending: true)],
            predicate: NSPredicate(format: "order.id == %@", order.id! as CVarArg)
        )
        entriesFetchedRequest = FetchRequest(
            entity: OrderEntry.entity(),
            sortDescriptors: [NSSortDescriptor(keyPath: \OrderEntry.quantity, ascending: false)],
            predicate: NSPredicate(format: "order.id == %@", order.id! as CVarArg)
        )
    }
    
    var body : some View {
        NavigationView {
            Form {
                Section(header: Text("Order Info")) {
                    Text("Customer Name: \(order.customerName ?? "unknown product")")
                    Text("Order Date: \(formattedDate(order.orderDate))")
                    Text("Products Count: \(productsCount())")
                }
                Section(header: Text("Products List")) { ForEach(entries) { entry in
                    VStack(alignment: .leading) {
                        Text(entry.product?.name ?? "unknown product")
                        Text("Quantity: \(entry.quantity)")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                        }
                    }
                }
                Section(header: Text("Status History")) {
                    ForEach(statuses) { status in
                        VStack(alignment: .leading) {
                            Text(status.status ??  "unknown status")
                            Text("Date: \(formattedDate(status.date))")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                    }
                }
            } .navigationTitle("Order Details")
        }
    }

    func productsCount() -> String {
        var productsCount = 0
        for entry in entries {
            productsCount += Int(entry.quantity)
        }
        return String(productsCount)
    }
        
    func formattedDate(_ date: Optional<Date>) -> String {
        if let date = date {
            let formatter = DateFormatter()
            formatter.dateFormat = "yyyy-MM-dd HH:mm"
            return formatter.string(from: date)
        } else {
            return "unknown date"
        }
    }
    
}
