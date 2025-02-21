//
//  SignInView.swift
//  ShoppingList
//
//  Created by user271005 on 2/20/25.
//

import WebKit
import SwiftUI
import OAuthSwift
import GoogleSignIn
import GoogleSignInSwift
import AuthenticationServices


struct SignInView: View {
    
    
    private struct Errors {
        var loginPassword: String?
        var loginUsername: String?
        var credentialsFailed: String?
    }
    
    @State private var login: LoginTemp = LoginTemp()
    @State private var errors: Errors = Errors()
    
    @Binding var isLoading: Bool
    @Binding var loadinText: String
    @Binding var selectedTab: LoginView.Tab
    @Binding var isLoggedIn: Bool
    
    var body: some View {
        VStack {
            VStack(spacing: 15) {
                Text("Sign In")
                    .font(.title)
                Spacer()
                ConditionalErrorText(error: $errors.credentialsFailed)
                
                TextField("Email", text: $login.username)
                    .padding()
                    .frame(width: 300, height: 50)
                    .overlay(
                        Rectangle()
                            .frame(height: 1)
                            .foregroundColor(.gray),
                        alignment: .bottom
                    )
                ConditionalErrorText(error: $errors.loginUsername)
                
                SecureField("Password", text: $login.password)
                    .padding()
                    .frame(width: 300, height: 50)
                    .overlay(
                        Rectangle()
                            .frame(height: 1)
                            .foregroundColor(.gray),
                        alignment: .bottom
                    )
                ConditionalErrorText(error: $errors.loginPassword)
                
                Spacer()
                ActionButton(text: "Sign In", action: signIn, bgColor: Color.green)
                ActionButton(text: "Sign In with GitHub", action: handleSignInWithGitHub, bgColor: Color.clear, ndColor: .red, borderWidth: 2.0)
                ActionButton(text: "Sign In with Google", action: handleSignInWithGoogle, bgColor: Color.clear, ndColor: .red, borderWidth: 2.0)
                Spacer()
            }
        }
    }
    
    func handleSignInWithGitHub() {
        let oauthswift = OAuth2Swift(
            consumerKey: "Ov23liDnbqjBVQ8l58T9",
            consumerSecret: "YOUR_GITHUB_CLIENT_SECRET", // for development only
            authorizeUrl: "https://github.com/login/oauth/authorize",
            accessTokenUrl: "https://github.com/login/oauth/access_token",
            responseType: "code"
        )

        oauthswift.authorizeURLHandler = OAuthWebViewController()
        
        let auth = oauthswift.authorize(
            withCallbackURL: URL(string: "com.shopping-list.apps://oauth-callback/github")!,
            scope: "user",
            state: "OAUTH_STATE") { result in
                switch result {
                case .success(let (credential, _, _)):
                    let data = OAuthCredentialsJSON(
                        email: "",
                        accessToken: credential.oauthToken
                    )
                    WebRequests.shared.postCredentials(crednetials: data)
                    isLoggedIn = true
                case .failure(let error):
                    print(error.localizedDescription)
                }
            }
        
    }
    
    func getRootViewController() -> UIViewController? {
        guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let window = windowScene.windows.first else {
            return nil
        }
        return window.rootViewController
    }
    
    func handleSignInWithGoogle() {
        guard let rootViewController = getRootViewController() else {
            print("Failed to get the root view controller")
            return
        }
        
        GIDSignIn.sharedInstance.signIn(withPresenting: rootViewController) { signInResult, error in
            guard let result = signInResult else {
                return
            }
            guard let profile = result.user.profile else {
                return
            }
            let data = OAuthCredentialsJSON(
                email: profile.email,
                accessToken: result.user.accessToken.tokenString
            )
            WebRequests.shared.postCredentials(crednetials: data)
            isLoggedIn = true
        }
    }

    
    private func signIn() {
        validateUsername()
        validateLoginPassword()
        
        if errors.loginUsername != nil || errors.loginPassword != nil {
            return
        }
        
        isLoading = true
        loadinText = "Verifying..."
        DispatchQueue.global().asyncAfter(deadline: .now() + 2) {
            WebRequests.shared.signIn(
                login: login,
                doAfter: { success in
                    DispatchQueue.main.async {
                        isLoading = false
                        isLoggedIn = success
                        clearForm()
                        if !success {
                            errors.credentialsFailed = "Invalid username or password"
                        }
                    }
                }
            )
        }
    }
    
    private func clearForm() {
        login = LoginTemp()
        errors = Errors()
    }

    private func validateUsername() {
        let username: String = login.username
        if username.isEmpty {
            errors.loginUsername = "Username must not be empty"
        } else {
            errors.loginUsername = nil
        }
    }
        
    private func validateLoginPassword() {
        let password: String = login.password
        if password.isEmpty {
            errors.loginPassword = "Password must not be empty"
        } else {
            errors.loginPassword = nil
        }
    }
    
}
