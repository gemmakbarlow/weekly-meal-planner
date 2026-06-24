import Foundation
import UniformTypeIdentifiers
import CoreTransferable

/// Identifies a meal being dragged and where it came from, so the drop target can apply
/// the correct move (day→day, tray→day, or day→tray).
struct MealDragPayload: Codable, Transferable {
    enum Origin: Codable, Equatable {
        case day(Weekday)
        case tray
    }

    var mealID: UUID
    var origin: Origin

    static var transferRepresentation: some TransferRepresentation {
        CodableRepresentation(contentType: .mealDragPayload)
    }
}

extension UTType {
    static let mealDragPayload = UTType(exportedAs: "com.gemma.mealplanner.mealdrag")
}
