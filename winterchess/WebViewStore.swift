//
//  WebViewStore.swift
//  winterchess
//
//  Created by Jordi Baldó on 20/05/2026.
//


import SwiftUI
import WebKit

final class WebViewStore: ObservableObject {
    @Published var canGoBack = false
    @Published var canGoForward = false
    @Published var isLoading = false
    @Published var title = ""

    var webView: WKWebView?
}

struct WebView: UIViewRepresentable {
    let url: URL
    @ObservedObject var store: WebViewStore

    func makeCoordinator() -> Coordinator {
        Coordinator(store: store)
    }

    func makeUIView(context: Context) -> WKWebView {
        let deviceId = DeviceId.get()

        let contentController = WKUserContentController()
        let script = """
        window.appDeviceId = "\(deviceId)";
        localStorage.setItem("appDeviceId", "\(deviceId)");
        """
        let userScript = WKUserScript(
            source: script,
            injectionTime: .atDocumentStart,
            forMainFrameOnly: true
        )
        contentController.addUserScript(userScript)

        let config = WKWebViewConfiguration()
        config.userContentController = contentController

        let webView = WKWebView(frame: .zero, configuration: config)
        webView.navigationDelegate = context.coordinator
        webView.uiDelegate = context.coordinator
        webView.allowsBackForwardNavigationGestures = true

        store.webView = webView
        context.coordinator.startObserving(webView)

        let request = URLRequest(url: url)
        webView.load(request)

        return webView
    }

    func updateUIView(_ webView: WKWebView, context: Context) {
    }

    final class Coordinator: NSObject, WKNavigationDelegate, WKUIDelegate {
        private let store: WebViewStore
        private var observers: [NSKeyValueObservation] = []
        private let allowedHost: String?

        init(store: WebViewStore, allowedHost: String? = nil) {
            self.store = store
            self.allowedHost = allowedHost
        }

        func startObserving(_ webView: WKWebView) {
            observers.append(
                webView.observe(\.canGoBack, options: [.initial, .new]) { [weak self] webView, _ in
                    self?.store.canGoBack = webView.canGoBack
                }
            )

            observers.append(
                webView.observe(\.canGoForward, options: [.initial, .new]) { [weak self] webView, _ in
                    self?.store.canGoForward = webView.canGoForward
                }
            )

            observers.append(
                webView.observe(\.isLoading, options: [.initial, .new]) { [weak self] webView, _ in
                    self?.store.isLoading = webView.isLoading
                }
            )

            observers.append(
                webView.observe(\.title, options: [.initial, .new]) { [weak self] webView, _ in
                    self?.store.title = webView.title ?? ""
                }
            )
        }

        func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) {
            store.isLoading = true
        }

        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            store.isLoading = false
            store.title = webView.title ?? ""
        }

        func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
            store.isLoading = false
        }

        func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
            store.isLoading = false
        }

        func webView(_ webView: WKWebView,
                     decidePolicyFor navigationAction: WKNavigationAction,
                     decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {

            guard let targetURL = navigationAction.request.url else {
                decisionHandler(.allow)
                return
            }

            let scheme = targetURL.scheme?.lowercased()

            if scheme == "tel" || scheme == "mailto" || scheme == "maps" {
                UIApplication.shared.open(targetURL)
                decisionHandler(.cancel)
                return
            }

            if navigationAction.targetFrame == nil {
                UIApplication.shared.open(targetURL)
                decisionHandler(.cancel)
                return
            }

            if let host = urlHost(from: webView.url),
               let targetHost = targetURL.host,
               targetHost != host {
                UIApplication.shared.open(targetURL)
                decisionHandler(.cancel)
                return
            }

            decisionHandler(.allow)
        }

        private func urlHost(from url: URL?) -> String? {
            url?.host?.lowercased()
        }
    }
}