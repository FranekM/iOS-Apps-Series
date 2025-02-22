
import SwiftUI
import CardScan
import StripePaymentSheet

struct PaymentView: View {
    @EnvironmentObject var cart: CartSharedState
    @EnvironmentObject var bought: BoughtSharedState
    @Environment(\.presentationMode) var presentationMode
    @ObservedObject var model = MyBackendModel()
    
    @State private var payment = PaymentTemp()
    @State private var showingScanner: Bool = false
    
    @Binding var customerName: String
    @Binding var paymentCompleted: Bool

    var body: some View {
        Form {
            Section(header: Text("Total amount to pay")) {
                Text(String(cart.getTotalPrice()))
            }
            
            Section(header: Text("Card Information")) {
                TextField("Card Number", text: $payment.cardNumber)
                    .keyboardType(.numberPad)
                
                TextField("Expiration Date (MM/YY)", text: $payment.expirationDate)
                    .keyboardType(.numberPad)
                
                SecureField("CVV", text: $payment.cvv)
                    .keyboardType(.numberPad)
                
                Button(action: {
                    showingScanner = true
                }) {
                    Text("Scan Card")
                }
            }
            
            Section {
                Button(action: submitPayment) {
                    Text("Pay")
                }
            }
            
            Section(header: Text("Pay with Stripe")) {
                if let paymentSheet = model.paymentSheet {
                    PaymentSheet.PaymentButton(
                        paymentSheet: paymentSheet,
                        onCompletion: { paymentResult in
                            model.onPaymentCompletion(result: paymentResult)
                            paymentWithStripe(paymentResult: paymentResult)
                        }
                    ) {
                        Text("Pay with stripe")
                    }
                } else {
                    Text("Loading…")
                }
                if let result = model.paymentResult {
                    switch result {
                    case .completed:
                        Text("Payment complete")
                    case .failed(let error):
                        Text("Payment failed: \(error.localizedDescription)")
                    case .canceled:
                        Text("Payment canceled")
                    }
                }
            }
        }
        .onAppear {
            model.preparePaymentSheet(amount: Int(cart.getTotalPrice() * 100))
        }
        .sheet(isPresented: $showingScanner) {
            CardScannerView(
                cardNumber: $payment.cardNumber,
                expirationDate: $payment.expirationDate,
                cvv: $payment.cvv
            )
        }
    }

    func paymentWithStripe(paymentResult: PaymentSheetResult) {
        if case .completed = paymentResult {
            doAfterPaymentComplete()
        }
    }
    
    func submitPayment() {
        guard !payment.cardNumber.isEmpty, !payment.expirationDate.isEmpty, !payment.cvv.isEmpty else {
            print("Please fill in all fields")
            return
        }
        let paymentJSON = PaymentJSON(
            cardNumber: payment.cardNumber,
            expirationDate: payment.expirationDate,
            cvv: payment.cvv,
            amount: Int(cart.getTotalPrice() * 100)
        )
        WebRequests.shared.postPayment(payment: paymentJSON, doAfter: doAfterPaymentComplete)
        print("Payment submitted: \(payment)")
    }
    
    func doAfterPaymentComplete() {
        WebRequests.shared.postOrderFromCart(cartEntries: cart.entries, customerName: customerName)
        for e in cart.entries {
            bought.entries.append(e)
        }
        cart.entries.removeAll()
        paymentCompleted = true
    }
}



//struct PaymentFormView_Previews: PreviewProvider {
//    static var previews: some View {
//        PaymentView()
//    }
//}
