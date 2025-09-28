//
//  WebView.swift
//  JsonPlacerHolderMobileSite
//
//  Created by İlker Memişoğlu on 28.09.2025.
//

import SwiftUI
import WebKit

struct WebView: UIViewRepresentable {
    let url: URL
    @Binding var canGoBack: Bool
    @Binding var canGoForward: Bool
    @Binding var currentURL: String
    let webView: WKWebView

    func makeCoordinator() -> Coordinator {
        Coordinator(parent: self)
    }

    func makeUIView(context: Context) -> WKWebView {
        webView.navigationDelegate = context.coordinator
        return webView
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {
        let request = URLRequest(url: url)
        if uiView.url == nil {
            uiView.load(request)
        }
        // keep navigation availability in sync - dispatch to main queue to avoid state modification during view update
        DispatchQueue.main.async {
            context.coordinator.updateNavigationStates(for: uiView)
        }
    }

    class Coordinator: NSObject, WKNavigationDelegate {
        var parent: WebView

        init(parent: WebView) {
            self.parent = parent
        }

        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            DispatchQueue.main.async {
                self.updateNavigationStates(for: webView)
                self.updateCurrentURL(for: webView)
            }
        }

        func webView(_ webView: WKWebView, didCommit navigation: WKNavigation!) {
            DispatchQueue.main.async {
                self.updateNavigationStates(for: webView)
            }
        }

        func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) {
            DispatchQueue.main.async {
                self.updateNavigationStates(for: webView)
            }
        }

        func updateNavigationStates(for webView: WKWebView) {
            parent.canGoBack = webView.canGoBack
            parent.canGoForward = webView.canGoForward
        }
        
        func updateCurrentURL(for webView: WKWebView) {
            if let url = webView.url {
                parent.currentURL = url.absoluteString
            }
        }
    }
}
