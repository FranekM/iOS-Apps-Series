//
//  DataModelJSON.swift
//  ShoppingList
//
//  Created by user251348 on 12/20/24.
//

import Foundation

struct PaymentTemp {
    var cardNumber: String = ""
    var expirationDate: String = ""
    var cvv: String = ""
    var amount: Int = 0
}

struct PaymentJSON : Codable {
    var cardNumber: String
    var expirationDate: String
    var cvv: String
    var amount: Int
}

struct PaymentStripeJSON : Codable {
    var amount: Int = 0
    var currency: String = "pln"
}

struct CartEntryTemp : Identifiable {
    var id = UUID()
    var product: Product
    var quantity: Int
}

struct OAuthCredentialsJSON: Codable {
    var email: String
    var accessToken: String
}


struct LoginTemp {
    var username: String = ""
    var password: String = ""
}

struct PersonTemp : Identifiable {
    var id: UUID = UUID()
    var name: String = ""
    var lastName: String = ""
    var email: String = ""
    var password: String = ""
    var passwordConfirmation: String = ""
    var agreement1: Bool = false
    var agreement2: Bool = false
}

struct ProductTemp : Identifiable {
    var id: UUID = UUID()
    var name: String = ""
    var desc: String = ""
    var price: Float = 0.0
    var isAvailable: Bool = false
    var quantity: Int32 = 0
    var specifications: [SpecificationEntryTemp] = []
}

struct SpecificationEntryTemp : Identifiable {
    var id: UUID = UUID()
    var key: String = ""
    var value: String = ""
}

struct LoginJSON : Codable {
    var username: String
    var password: String
}

struct PersonJSON : Codable {
    var id: UUID
    var name: String
    var lastName: String
    var email: String
    var password: String
    var agreement1: Bool
    var agreement2: Bool
}

struct CategoryJSON : Codable {

    var id: UUID
    var name: String
    var products: [ProductJSON]
    
}

struct ProductJSON : Codable {
    
    var id: UUID
    var name: String
    var desc: String
    var price: Float
    var isAvailable: Bool
    var quantity: Int32
    var specificationEntries: [SpecificationEntryJSON]
    
}
        
struct SpecificationEntryJSON : Codable {
    
    var id: UUID
    var key: String
    var value: String
    
}

struct OrderJSON : Codable {
    
    var id: UUID
    var customerName: String
    var orderDate: Date
    var orderEntries: [OrderEntryJSON]
    var statusHistory: [OrderStatusJSON]
    
}

struct OrderEntryJSON : Codable {
    
    var id: UUID
    var quantity: Int
    var productId: UUID
    
}

struct OrderStatusJSON : Codable {
    
    var id: UUID
    var date: Date
    var status: OrderStatusEnumJSON
    
}

enum OrderStatusEnumJSON : String, Codable {
    case pending = "Pending"
    case processing = "Processing"
    case shipped = "Shipped"
    case inTransit = "In Transit"
    case outForDelivery = "Out for Delivery"
    case delivered = "Delivered"
    case completed = "Completed"
    case cancelled = "Cancelled"
    case returned = "Returned"
    case failed = "Failed"
}
