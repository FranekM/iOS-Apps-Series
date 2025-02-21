//
//  ShoppingListApp.swift
//  ShoppingList
//
//  Created by user251348 on 11/28/24.
//

import SwiftUI
import CoreData
import OAuthSwift
import GoogleSignIn

@main
struct ShoppingListApp: App {
    let persistenceController = PersistenceController.shared
    let webRequests = WebRequests.shared
    
    @UIApplicationDelegateAdaptor(AppDelegate.self)
    var delegate
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
                .onOpenURL { url in
                    print("Recived in content view url \(url)")
                    if url.host == "oauth-callback" {
                        OAuthSwift.handle(url: url)
                    } else {
                        GIDSignIn.sharedInstance.handle(url)
                    }
                }
        }
    }
    
    init() {
        webRequests.downloadAndSave()
    }
    
}
 
class AppDelegate: NSObject, UIApplicationDelegate {
    
    func application(
        _ app: UIApplication,
        open url: URL, options: [UIApplication.OpenURLOptionsKey : Any] = [:]
    ) -> Bool {
        var handled: Bool
        
        print("Recived url \(url)")
        
        if url.host == "oauth-callback" {
            OAuthSwift.handle(url: url)
            return true
        }
        
        handled = GIDSignIn.sharedInstance.handle(url)
        if handled {
            return true
        }
        
        return false
    }
    
    func scene(_ scene: UIScene, openURLContexts URLContexts: Set<UIOpenURLContext>) {
        guard let url = URLContexts.first?.url else {
            return
        }
        if url.host == "oauth-callback" {
            OAuthSwift.handle(url: url)
        }
    }
    
}
