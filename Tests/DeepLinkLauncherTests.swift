import Testing
import Foundation
@testable import MealPlanner

struct DeepLinkLauncherTests {
    @Test func seamlessURLs() {
        #expect(DeepLinkLauncher.appURL(for: .seamless) == URL(string: "seamless://"))
        #expect(DeepLinkLauncher.webURL(for: .seamless) == URL(string: "https://www.seamless.com"))
    }

    @Test func resyURLs() {
        #expect(DeepLinkLauncher.appURL(for: .resy) == URL(string: "resy://"))
        #expect(DeepLinkLauncher.webURL(for: .resy) == URL(string: "https://resy.com"))
    }
}
