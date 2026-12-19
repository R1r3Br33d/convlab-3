import SwiftUI
import WebKit

struct ContentView: View {
    @State private var isLoading = true
    @State private var loadError: String?
    @State private var reloadToken = UUID()

    var body: some View {
        ZStack {
            ConvLabWebView(
                url: ConvLabShellConfiguration.url,
                isLoading: $isLoading,
                loadError: $loadError
            )
            .id(reloadToken)

            if isLoading && loadError == nil {
                ProgressView("Loading ConvLab")
            }

            if let loadError {
                VStack(spacing: 12) {
                    Text("Unable to load ConvLab")
                        .font(.headline)
                    Text(loadError)
                        .font(.caption)
                        .multilineTextAlignment(.center)
                    Button("Retry") {
                        self.loadError = nil
                        isLoading = true
                        reloadToken = UUID()
                    }
                }
                .padding()
            }
        }
        .ignoresSafeArea(edges: .bottom)
    }
}

enum ConvLabShellConfiguration {
    static var url: URL {
        if let configured = Bundle.main.object(
            forInfoDictionaryKey: "CONVLAB_URL"
        ) as? String,
           let url = URL(string: configured),
           !configured.isEmpty {
            return url
        }
        return URL(string: "http://127.0.0.1:8787/dialog")!
    }
}

struct ConvLabWebView: UIViewRepresentable {
    let url: URL
    @Binding var isLoading: Bool
    @Binding var loadError: String?

    func makeUIView(context: Context) -> WKWebView {
        let configuration = WKWebViewConfiguration()
        configuration.allowsInlineMediaPlayback = true

        let webView = WKWebView(frame: .zero, configuration: configuration)
        webView.navigationDelegate = context.coordinator
        webView.allowsBackForwardNavigationGestures = true
        webView.scrollView.contentInsetAdjustmentBehavior = .automatic
        webView.load(URLRequest(url: url))
        return webView
    }

    func updateUIView(_ webView: WKWebView, context: Context) {
        if webView.url == nil {
            webView.load(URLRequest(url: url))
        }
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(isLoading: $isLoading, loadError: $loadError)
    }

    final class Coordinator: NSObject, WKNavigationDelegate {
        @Binding var isLoading: Bool
        @Binding var loadError: String?

        init(isLoading: Binding<Bool>, loadError: Binding<String?>) {
            _isLoading = isLoading
            _loadError = loadError
        }

        func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) {
            isLoading = true
            loadError = nil
        }

        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            isLoading = false
        }

        func webView(
            _ webView: WKWebView,
            didFailProvisionalNavigation navigation: WKNavigation!,
            withError error: Error
        ) {
            isLoading = false
            loadError = error.localizedDescription
        }

        func webView(
            _ webView: WKWebView,
            didFail navigation: WKNavigation!,
            withError error: Error
        ) {
            isLoading = false
            loadError = error.localizedDescription
        }
    }
}
