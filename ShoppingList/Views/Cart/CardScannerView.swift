import SwiftUI
import BlinkCard

struct CardScannerView: UIViewControllerRepresentable {
    @Binding var cardNumber: String
    @Binding var expirationDate: String
    @Binding var cvv: String

    func makeCoordinator() -> Coordinator {
        return Coordinator(self)
    }

    func makeUIViewController(context: Context) -> MBCBlinkCardOverlayViewController {
//        MBCMicroblinkSDK.shared().setLicenseKey("YOUR_MICROBLINK_LICENSE_KEY", errorCallback: { _ in print("BlinkCard error")} )
        let settings = MBCBlinkCardOverlaySettings()
        let recognizer = MBCBlinkCardRecognizer()
        let recognizerCollection = MBCRecognizerCollection(recognizers: [recognizer])
        let overlayViewController = MBCBlinkCardOverlayViewController(settings: settings, recognizerCollection: recognizerCollection, delegate: context.coordinator)
        return overlayViewController
    }

    func updateUIViewController(_ uiViewController: MBCBlinkCardOverlayViewController, context: Context) {}

    class Coordinator: NSObject, MBCBlinkCardOverlayViewControllerDelegate {
        var parent: CardScannerView
        var recognizer: MBCBlinkCardRecognizer

        init(_ parent: CardScannerView) {
            self.parent = parent
            self.recognizer = MBCBlinkCardRecognizer()
        }

        func blinkCardOverlayViewControllerDidFinishScanning(_ blinkCardOverlayViewController: MBCBlinkCardOverlayViewController, state: MBCRecognizerResultState) {
            if state == .valid {
                let recognizerResult = self.recognizer.result
                parent.cardNumber = recognizerResult.cardNumber
                let expiryDate = recognizerResult.expiryDate
                let month = expiryDate.month
                let year = expiryDate.year
                parent.expirationDate = String(format: "%02d/%02d", month, year % 100)
                parent.cvv = recognizerResult.cvv
            }
            blinkCardOverlayViewController.dismiss(animated: true, completion: nil)
        }

        func blinkCardOverlayViewControllerDidTapClose(_ blinkCardOverlayViewController: MBCBlinkCardOverlayViewController) {
            blinkCardOverlayViewController.dismiss(animated: true, completion: nil)
        }
    }
}
