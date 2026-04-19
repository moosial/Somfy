import Foundation

enum Constants {
    // Replace with your free key from https://fdc.nal.usda.gov/api-guide.html
    // DEMO_KEY = 30 req/min, 50 req/day
    static let usdaApiKey = "DEMO_KEY"

    enum Nutrition {
        static let caloriesPerGramProtein:  Double = 4
        static let caloriesPerGramCarb:     Double = 4
        static let caloriesPerGramFat:      Double = 9
        static let caloriesPerGramFiber:    Double = 2
    }

    enum UI {
        static let proteinColor  = "systemBlue"
        static let carbColor     = "systemOrange"
        static let fatColor      = "systemYellow"
        static let fiberColor    = "systemGreen"
        static let waterColor    = "systemCyan"
        static let calorieColor  = "systemRed"
    }

    enum WaterQuickAddML: Double, CaseIterable {
        case small  = 150
        case medium = 250
        case large  = 330
        case bottle = 500

        var label: String {
            switch self {
            case .small:  return "150 ml"
            case .medium: return "250 ml"
            case .large:  return "330 ml"
            case .bottle: return "500 ml"
            }
        }

        var icon: String {
            switch self {
            case .small:  return "cup.and.saucer.fill"
            case .medium: return "mug.fill"
            case .large:  return "takeoutbag.and.cup.and.straw.fill"
            case .bottle: return "waterbottle.fill"
            }
        }
    }
}
