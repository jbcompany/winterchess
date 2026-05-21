//
//  ContentView.swift
//  winterchess
//
//  Created by Jordi Baldó on 20/05/2026.
//

import SwiftUI
import WebKit

struct ContentView: View {
    @StateObject private var store = WebViewStore()

    private let startURL = URL(string: "https://tu-web-publicada.com")!

    var body: some View {
        NavigationStack {
            ZStack {
                WebView(url: startURL, store: store)
                    .ignoresSafeArea(edges: .bottom)

                if store.isLoading {
                    VStack {
                        ProgressView("Cargando...")
                            .padding(12)
                            .background(.ultraThinMaterial)
                            .cornerRadius(12)
                    }
                }
            }
            .navigationTitle(store.title.isEmpty ? "Mi App" : store.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItemGroup(placement: .bottomBar) {
                    Button {
                        store.webView?.goBack()
                    } label: {
                        Image(systemName: "chevron.backward")
                    }
                    .disabled(!store.canGoBack)

                    Button {
                        store.webView?.goForward()
                    } label: {
                        Image(systemName: "chevron.forward")
                    }
                    .disabled(!store.canGoForward)

                    Spacer()

                    Button {
                        store.webView?.reload()
                    } label: {
                        Image(systemName: "arrow.clockwise")
                    }
                }
            }
        }
    }
}
