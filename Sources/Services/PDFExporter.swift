import SwiftUI
import UIKit

/// Renders a week to a single-page US-Letter PDF in the temp directory and returns its URL,
/// ready to hand to the share sheet (email / AirDrop / print).
enum PDFExporter {
    @MainActor
    static func makePDF(for week: WeekPlan, provider: WeekProvider, weekTitle: String) -> URL {
        let view = PrintableWeekView(week: week, provider: provider, weekTitle: weekTitle)
        let renderer = ImageRenderer(content: view)
        renderer.proposedSize = ProposedViewSize(width: 612, height: 792)

        let pageRect = CGRect(x: 0, y: 0, width: 612, height: 792)
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("DinnerPlan.pdf")

        renderer.render { size, renderInContext in
            guard let consumer = CGDataConsumer(url: url as CFURL),
                  let context = CGContext(consumer: consumer, mediaBox: nil, nil) else { return }
            var box = pageRect
            context.beginPage(mediaBox: &box)
            renderInContext(context)
            context.endPage()
            context.closePDF()
        }
        return url
    }
}
