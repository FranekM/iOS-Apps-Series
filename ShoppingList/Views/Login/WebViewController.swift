//
//  WebViewController.swift
//  ShoppingList
//
//  Created by user271005 on 2/21/25.
//

import UIKit
@preconcurrency import WebKit
import OAuthSwift

class OAuthWebViewController: UIViewController, OAuthSwiftURLHandlerType {
    var targetURL: URL?
    var webView: WKWebView!

    override func viewDidLoad() {
        super.viewDidLoad()
        self.webView = WKWebView()
        self.webView.navigationDelegate = self
        self.view.addSubview(webView)
        webView.frame = self.view.bounds
        webView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
    }

    func handle(_ url: URL) {
        self.targetURL = url
        guard let rootViewController = UIApplication.shared.windows.first?.rootViewController else {
            print("Failed to get the root view controller")
            return
        }

        if isViewLoaded {
            webView.load(URLRequest(url: url))
        } else {
            self.loadViewIfNeeded()
            webView.load(URLRequest(url: url))
        }

        rootViewController.present(self, animated: true, completion: nil)
    }
}

extension OAuthWebViewController: WKNavigationDelegate {
    func webView(_ webView: WKWebView, decidePolicyFor navigationAction: WKNavigationAction, decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
        if let url = navigationAction.request.url, url.scheme == "com.shopping-list.apps" {
            print("Have recieved \(url)")
            OAuthSwift.handle(url: url)
            self.dismiss(animated: true, completion: nil)
            decisionHandler(.cancel)
            return
        }
        decisionHandler(.allow)
    }
}

