//
//  SignUpView.swift
//  ShoppingList
//
//  Created by user271005 on 2/20/25.
//

import SwiftUI

struct SignUpView: View {
    
    private struct Errors {
        var email: String?
        var passwd: String?
        var passwdConf: String?
        var name: String?
        var lastName: String?
        var agr1: String?
        var agr2: String?
    }
    
    @State private var person: PersonTemp = PersonTemp()
    @State private var errors: Errors = Errors()
    
    @Binding var isLoading: Bool
    @Binding var loadinText: String
    @Binding var selectedTab: LoginView.Tab
    
    var body : some View {
        
        VStack {
            Text("SIGN UP")
                .font(.title)
            Form {
                Section(header: Text("Personal Info")) {
                    TextField("Name", text: $person.name)
                        .onChange(of: person.name) { _, _ in self.validateName() }
                    ConditionalErrorText(error: $errors.name)
                    
                    TextField("Last Name", text: $person.lastName)
                        .onChange(of: person.lastName) { _, _ in self.validateLastName() }
                    ConditionalErrorText(error: $errors.lastName)
                    
                    TextField("Email", text: $person.email)
                        .onChange(of: person.email) { _, _ in self.validateEmail() }
                    ConditionalErrorText(error: $errors.email)
                }
                Section(header: Text("Password")) {
                    SecureField("Password", text: $person.password)
                        .onChange(of: person.password) { _, _ in self.validatePassword() }
                    ConditionalErrorText(error: $errors.passwd)
                    
                    SecureField("Confirm password", text: $person.passwordConfirmation)
                        .onChange(of: person.passwordConfirmation) { _, _ in self.validateConfirmPassword() }
                    ConditionalErrorText(error: $errors.passwdConf)
                }
                Section(header: Text("Agreements")) {
                    Toggle("I accept privacy policy*", isOn: $person.agreement1)
                        .onChange(of: person.agreement1) { _, _ in self.validateAgr1() }
                    ConditionalErrorText(error: $errors.agr1)
                    
                    Toggle("I accept terms of use*", isOn: $person.agreement2)
                        .onChange(of: person.agreement2) { _, _ in self.validateAgr2() }
                    ConditionalErrorText(error: $errors.agr2)
                }
            }
            ActionButton(text: "Sign Up", action: signUp, bgColor: Color.green)
        }
        
    }
    
    private func signUp() {
        validateEmail()
        validateName()
        validateLastName()
        validatePassword()
        validateConfirmPassword()
        validateAgr1()
        validateAgr2()
        
        if errors.name != nil
            || errors.lastName != nil
            || errors.email != nil
            || errors.passwd != nil
            || errors.passwdConf != nil
            || errors.agr1 != nil
            || errors.agr2 != nil {
            return
        }
        
        isLoading = true
        loadinText = "Creating new account..."
        DispatchQueue.global().asyncAfter(deadline: .now() + 2) {
            WebRequests.shared.postPerson(
                person: person,
                doAfter: {
                    DispatchQueue.main.async {
                        isLoading = false
                        selectedTab = .signin
                        clearForm()
                    }
                }
            )
        }
    }
    
    private func clearForm() {
        person = PersonTemp()
        errors = Errors()
    }
    
    private func validateName() {
        let name: String = person.name
        if name.isEmpty {
            errors.name = "You must provide your name"
        } else {
            errors.name = nil
        }
    }
    
    private func validateLastName() {
        let name: String = person.lastName
        if name.isEmpty {
            errors.lastName = "You must provide your last name"
        } else {
            errors.lastName = nil
        }
    }
    
    private func validateEmail() {
        let email: String = person.email
        let emailRegEx = "^[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}$"
        let emailPred = NSPredicate(format:"SELF MATCHES %@", emailRegEx)
        if emailPred.evaluate(with: email) {
            errors.email = nil
        } else {
            errors.email = "Ivalid email format"
        }
    }
    
    private func validatePassword() {
        let passwd: String = person.password
        let strongPasswordRegex = "^(?=.*[a-z])(?=.*[A-Z])(?=.*\\d)(?=.*[!@#$%^&*])[A-Za-z\\d!@#$%^&*]{8,}$"
        let passwdPred = NSPredicate(format:"SELF MATCHES %@", strongPasswordRegex)
        if passwdPred.evaluate(with: passwd) {
            errors.passwd = nil
        } else {
            errors.passwd = "Password must be at least 8 character long and contain a least one upper-case letter, at least one number and at least one special character: !@#$%^&*"
        }
    }
    
    private func validateConfirmPassword() {
        let passwd1: String = person.password
        let passwd2: String = person.passwordConfirmation
        if passwd1 == passwd2 {
            errors.passwdConf = nil
        } else {
            errors.passwdConf = "Passwords are not the same"
        }
    }
    
    private func validateAgr1() {
        if person.agreement1 {
            errors.agr1 = nil
        } else {
            errors.agr1 = "You must accept privacy policy"
        }
    }
    
    private func validateAgr2() {
        if person.agreement2 {
            errors.agr2 = nil
        } else {
            errors.agr2 = "You must accept terms of use"
        }
    }
    
}
