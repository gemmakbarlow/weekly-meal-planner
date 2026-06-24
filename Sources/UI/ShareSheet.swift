import SwiftUI
import UIKit

/// Thin wrapper over `UIActivityViewController` so the exported PDF can be emailed,
/// AirDropped, or printed from the standard iOS share sheet.
struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }

    func updateUIViewController(_ controller: UIActivityViewController, context: Context) {}
}
