//
//  ProductDetailedView.swift
//  ShoppingList
//
//  Created by user251348 on 12/9/24.
//

import SwiftUI
import CoreData

struct ProductDetailView: View {
    let product: Product
    @EnvironmentObject var cart: CartSharedState
    
    @State private var selectedNumber: Int = 1
    @State private var showAlert: Bool = false
    
    private var specificationsFetchedRequest: FetchRequest<SpecificationEntry>
    private var specifications: FetchedResults<SpecificationEntry> {
        specificationsFetchedRequest.wrappedValue
    }
    
    init(product: Product) {
        self.product = product
        specificationsFetchedRequest = FetchRequest(
            entity: SpecificationEntry.entity(),
            sortDescriptors: [NSSortDescriptor(keyPath: \SpecificationEntry.key, ascending: true)],
            predicate: NSPredicate(format: "product.id == %@", product.id! as CVarArg)
        )
    }

    var body: some View {
        VStack {
            VStack {
                Text("\"" + (product.name ?? "Unknown Product") + "\"")
                    .font(.title)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding()
                JustifiedTextView(text: product.desc ?? "description unavailable")
                    .padding()
                    .background(Color(UIColor.secondarySystemBackground))
            }
            .padding()
            
            if (product.isAvailable) {
                Text("Availeble: " + String(product.quantity) + " items")
                    .padding()
                Text("Price: " + String(product.price) + "PLN")
                HStack {
                    Stepper("\(selectedNumber)", value: $selectedNumber, in: 1...Int(product.quantity))
                        .frame(width: 130)
                        .padding()
                    Button(action: {
                        if (cart.entries.contains(where: { $0.product.id == product.id })) {
                            showAlert.toggle()
                        } else {
                            cart.entries.append(
                                CartEntryTemp(product: product, quantity: selectedNumber)
                            )
                        }
                    }) {
                        Label("Add to cart", systemImage: "cart")
                            .foregroundColor(Color.white)
                    }
                    .buttonStyle(BorderedButtonStyle())
                    .background(Color.blue)
                    .cornerRadius(10)
                    .padding()
                }.alert(isPresented: $showAlert) {
                    Alert(
                        title: Text("Information"),
                        message: Text("Product already in cart, do you wish to change quantity to \(selectedNumber)"),
                        primaryButton: .default(
                            Text("OK"),
                            action: {
                                if let index = cart.entries.firstIndex(where: { $0.product.id == product.id }) {
                                    cart.entries[index].quantity = selectedNumber
                                }
                            }
                        ),
                        secondaryButton: .cancel(
                            Text("Cancel")
                        )
                    )
                }
            } else {
                Text("Product unavaileble!")
                    .foregroundColor(.red)
                    .fontWeight(.bold)
                    .padding()
            }
            
            VStack(alignment: .center) {
                List {
                    ForEach(specifications.filter { $0.product == product }) { spec in
                        HStack {
                            VStack {
                                Text((spec.key ?? "unknown") + ":")
                            }
                            VStack {
                                Text(spec.value ?? "unknown")
                            }
                        }
                    }
                }
            }
        }
    }
}

struct JustifiedTextView: UIViewRepresentable {
    var text: String
    
    func makeUIView(context: Context) -> UITextView {
        let textView = UITextView()
        textView.isEditable = false
        textView.isScrollEnabled = true
        textView.backgroundColor = .clear
        textView.textAlignment = .justified
        textView.textContainer.lineBreakMode = .byWordWrapping
        textView.textContainerInset = .zero
        textView.textContainer.lineFragmentPadding = 0
        textView.text = text
        textView.font = UIFont.systemFont(ofSize: 16)
        textView.setContentHuggingPriority(.required, for: .vertical)
        textView.setContentHuggingPriority(.required, for: .horizontal)
        return textView
    }
    
    func updateUIView(_ uiView: UITextView, context: Context) {
        uiView.text = text
        let size = uiView.sizeThatFits(CGSize(width: UIScreen.main.bounds.width - 40, height: CGFloat.greatestFiniteMagnitude))
        uiView.frame.size = size
    }
    
    static func dismantleUIView(_ uiView: UITextView, coordinator: ()) {
        uiView.removeFromSuperview()
    }
}
