//
//  SignInView.swift
//  ShoppingList
//
//  Created by user271005 on 2/20/25.
//

import SwiftUI
import OAuthSwift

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
                ActionButton(text: "Sign In with google", action: {}, bgColor: Color.clear, ndColor: .red, borderWidth: 2.0)
                ActionButton(text: "Sign In with facebook", action: {}, bgColor: Color.clear, ndColor: .red, borderWidth: 2.0)
                Spacer()
            }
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
