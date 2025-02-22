//
//  ShoppingListApp.swift
//  ShoppingList
//
//  Created by user251348 on 11/28/24.
//

import SwiftUI
import CoreData
import OAuthSwift
import StripeCore
import BlinkCard

@main
struct ShoppingListApp: App {
    let persistenceController = PersistenceController.shared
    let webRequests = WebRequests.shared
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
                .onOpenURL { url in
                    let stripeHandled = StripeAPI.handleURLCallback(with: url)
                    if (!stripeHandled) {
                        // next
                    }
                }
        }
    }
    
    init() {
        webRequests.downloadAndSave()
        
        MBCMicroblinkSDK.shared().setLicenseKey("YOUR_MICROBLINK_LICENSE_KEY", errorCallback: { _ in print("BlinkCard error")} )

    }
    
}
