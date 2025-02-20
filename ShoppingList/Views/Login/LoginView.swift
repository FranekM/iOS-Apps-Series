//
//  LoginView.swift
//  ShoppingList
//
//  Created by user271005 on 2/17/25.
//

import SwiftUI


struct LoginView: View {
    
    enum Tab {
        case signin
        case signup
        case oauth
    }
    
    @State private var isLoading: Bool = false
    @State private var loadinText: String = ""
    @State private var selectedTab: Tab = .signin
    
    @Binding var isLoggedIn: Bool
    
    var body : some View {
        ZStack {
            TabView(selection: $selectedTab) {
                SignUpView(isLoading: $isLoading, loadinText: $loadinText, selectedTab: $selectedTab)
                    .tabItem {
                        Label("Sign up", systemImage: "person.badge.plus")
                    }
                    .tag(Tab.signup)
                SignInView(isLoading: $isLoading, loadinText: $loadinText, selectedTab: $selectedTab, isLoggedIn: $isLoggedIn)
                    .tabItem {
                        Label("Sign in", systemImage: "person")
                    }
                    .tag(Tab.signin)
                OAuthView()
                    .tabItem {
                        Label("OAuth", systemImage: "mouse")
                    }
                    .tag(Tab.oauth)
            }
            if isLoading {
                Color.black
                    .opacity(0.4)
                    .edgesIgnoringSafeArea(.all)
                VStack {
                    ProgressView(loadinText)
                        .padding()
                        .background(Color.white)
                        .cornerRadius(10)
                    
                }
            }
        }
    }
    
   
        
}

#Preview {
    @Previewable @State var isLoggedIn = false
    LoginView(isLoggedIn: $isLoggedIn)
}
