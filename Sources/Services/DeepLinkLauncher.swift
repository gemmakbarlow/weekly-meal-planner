import Foundation
#if canImport(UIKit)
import UIKit
#endif

/// Opens external destinations. Seamless/Resy are tried via their native app URL scheme
/// first, falling back to their website if the app is not installed.
struct DeepLinkLauncher {
    enum Target {
        case seamless
        case resy
    }

    static func appURL(for target: Target) -> URL {
        switch target {
        case .seamless: return URL(string: "seamless://")!
        case .resy: return URL(string: "resy://")!
        }
    }

    static func webURL(for target: Target) -> URL {
        switch target {
        case .seamless: return URL(string: "https://www.seamless.com")!
        case .resy: return URL(string: "https://resy.com")!
        }
    }

    /// Opens the target app, falling back to its website when the app is unavailable.
    func open(_ target: Target) {
        #if canImport(UIKit)
        let app = UIApplication.shared
        let appURL = Self.appURL(for: target)
        app.open(appURL, options: [:]) { success in
            if !success {
                app.open(Self.webURL(for: target))
            }
        }
        #endif
    }

    /// Opens an arbitrary meal link in the browser.
    func open(link: URL) {
        #if canImport(UIKit)
        UIApplication.shared.open(link)
        #endif
    }
}
