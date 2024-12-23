//
//  ShoppingListApp.swift
//  ShoppingList
//
//  Created by user251348 on 11/28/24.
//

import SwiftUI
import CoreData

@main
struct ShoppingListApp: App {
    let persistenceController = PersistenceController.shared
    let webRequests = WebRequests.shared
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
    
    init() {
        webRequests.downloadAndSave()
    }
    
}
