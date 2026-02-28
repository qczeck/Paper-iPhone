import Foundation

enum PaperAppType: String, CaseIterable, Identifiable {
    case origami = "Origami"
    case recipe = "Recipe"
    case phrasebook = "Phrasebook"
    case conversions = "Conversions"
    case puzzle = "Puzzle"
    case notepad = "Notepad"

    var id: String { rawValue }

    var description: String {
        switch self {
        case .origami: return "A fun origami pattern to fold"
        case .recipe: return "A recipe template to fill in"
        case .phrasebook: return "Common phrases in another language"
        case .conversions: return "Handy unit conversion charts"
        case .puzzle: return "A puzzle to keep your mind busy"
        case .notepad: return "Extra lined note space"
        }
    }

    var iconName: String {
        switch self {
        case .origami: return "bird"
        case .recipe: return "fork.knife"
        case .phrasebook: return "text.bubble"
        case .conversions: return "arrow.left.arrow.right"
        case .puzzle: return "puzzlepiece"
        case .notepad: return "note.text"
        }
    }

    var assetName: String {
        "paperapp_\(rawValue.lowercased())"
    }
}
