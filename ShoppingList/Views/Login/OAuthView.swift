//
//  OAuthView.swift
//  ShoppingList
//
//  Created by user271005 on 2/20/25.
//

import SwiftUI
import OAuthSwift

struct OAuthView: View {
    
    var body: some View {
        VStack {
            Text("OAuthSwift Example")
                .padding()
            OAuthSwiftView()
                .frame(height: 300)
        }
    }
        
}

struct OAuthSwiftView: UIViewControllerRepresentable {
    typealias UIViewControllerType = OAuthSwiftController

    func makeUIViewController(context: Context) -> OAuthSwiftController {
        let controller = OAuthSwiftController()
        return controller
    }

    func updateUIViewController(_ uiViewController: OAuthSwiftController, context: Context) {}
}

class OAuthSwiftController: UIViewController {
    var oauth2swift: OAuth2Swift!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        oauth2swift = OAuth2Swift(
            consumerKey: "YOUR_CLIENT_ID",
            consumerSecret: "YOUR_CLIENT_SECRET",
            authorizeUrl: "https://provider.com/authorize",
            accessTokenUrl: "https://provider.com/token",
            responseType: "code"
        )
        
        let _ = oauth2swift.authorize(
            withCallbackURL: URL(string: "oauth-swift://oauth-callback")!,
            scope: "your_scope", state:"OAUTH_STATE") { result in
                switch result {
                case .success(let (credential, _, _)):
                    print("Access Token: \(credential.oauthToken)")
                case .failure(let error):
                    print("Error: \(error.localizedDescription)")
                }
            }
    }
}

