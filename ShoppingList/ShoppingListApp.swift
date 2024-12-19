//
//  ShoppingListApp.swift
//  ShoppingList
//
//  Created by user251348 on 11/28/24.
//

import SwiftUI

@main
struct ShoppingListApp: App {
    let persistenceController = PersistenceController.shared
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
    
    func downloadAndSaveData() -> Void {
        
    }
}
