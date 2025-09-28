//
//  ContentView.swift
//  JsonPlacerHolderMobileSite
//
//  Created by İlker Memişoğlu on 28.09.2025.
//

import SwiftUI
import WebKit

struct ContentView: View {
    @State private var canGoBack: Bool = false
    @State private var canGoForward: Bool = false
    @State private var currentURL: String = "https://jsonplaceholder.typicode.com"
    @State private var addressText: String = "https://jsonplaceholder.typicode.com"
    @State private var isEditingAddress: Bool = false
    private let initialURL = URL(string: "https://jsonplaceholder.typicode.com")!
    private let webView: WKWebView = {
        let preferences = WKWebpagePreferences()
        preferences.allowsContentJavaScript = true

        let configuration = WKWebViewConfiguration()
        configuration.defaultWebpagePreferences = preferences

        let wv = WKWebView(frame: .zero, configuration: configuration)
        wv.allowsBackForwardNavigationGestures = true
        wv.scrollView.contentInsetAdjustmentBehavior = .never
        return wv
    }()

    var body: some View {
        VStack(spacing: 0) {
            // Address Bar
            HStack(spacing: 8) {
                // Back Button
                Button(action: { webView.goBack() }) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(canGoBack ? .primary : .secondary)
                }
                .disabled(!canGoBack)
                .buttonStyle(.plain)
                
                // Forward Button
                Button(action: { webView.goForward() }) {
                    Image(systemName: "chevron.right")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(canGoForward ? .primary : .secondary)
                }
                .disabled(!canGoForward)
                .buttonStyle(.plain)
                
                // Address Field
                HStack {
                    Image(systemName: "lock.fill")
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                    
                    if isEditingAddress {
                        TextField("Enter URL", text: $addressText)
                            .textFieldStyle(.plain)
                            .onSubmit {
                                loadURL()
                            }
                    } else {
                        Text(currentURL)
                            .foregroundColor(.primary)
                            .lineLimit(1)
                            .onTapGesture {
                                isEditingAddress = true
                                addressText = currentURL
                            }
                    }
                    
                    Spacer()
                    
                    if isEditingAddress {
                        Button("Go") {
                            loadURL()
                        }
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.blue)
                    } else {
                        Button(action: { webView.reload() }) {
                            Image(systemName: "arrow.clockwise")
                                .font(.system(size: 14))
                                .foregroundColor(.secondary)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(Color(.systemGray6))
                .cornerRadius(8)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(.ultraThickMaterial)
            
            WebView(url: initialURL, canGoBack: $canGoBack, canGoForward: $canGoForward, currentURL: $currentURL, webView: webView)
        }
    }
    
    private func loadURL() {
        isEditingAddress = false
        guard let url = URL(string: addressText) else { return }
        let request = URLRequest(url: url)
        webView.load(request)
    }
}

#Preview {
    ContentView()
}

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
#Preview {
    ContentView()
}
