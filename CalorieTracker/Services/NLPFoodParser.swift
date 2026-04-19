import Foundation
import NaturalLanguage

// MARK: - Result types

struct ParsedFoodEntry {
    var rawText: String
    var foodName: String
    var amountG: Double
    var unit: ParsedUnit
    var mealType: MealEntry.MealType?
    var matchedItem: FoodItem?
    var confidence: Double      // 0–1
}

enum ParsedUnit: String {
    case grams, milliliters, piece, cup, tablespoon, teaspoon, slice, portion

    var toGramsMultiplier: Double {
        switch self {
        case .grams:        return 1.0
        case .milliliters:  return 1.0  // density ≈ 1 for liquids
        case .piece:        return 1.0  // handled per food
        case .cup:          return 240.0
        case .tablespoon:   return 15.0
        case .teaspoon:     return 5.0
        case .slice:        return 30.0
        case .portion:      return 100.0
        }
    }
}

// MARK: - Parser

final class NLPFoodParser {
    static let shared = NLPFoodParser()

    // Meal time keywords
    private let mealKeywords: [String: MealEntry.MealType] = [
        "breakfast": .breakfast, "morning": .breakfast,
        "lunch": .lunch, "noon": .lunch, "midday": .lunch,
        "dinner": .dinner, "supper": .dinner, "evening": .dinner,
        "snack": .snacks, "snacks": .snacks, "treat": .snacks
    ]

    // Unit synonyms
    private let unitMap: [String: ParsedUnit] = [
        "g": .grams, "gram": .grams, "grams": .grams,
        "kg": .grams,   // handled with multiplier
        "ml": .milliliters, "milliliter": .milliliters, "milliliters": .milliliters,
        "l": .milliliters, "liter": .milliliters, "liters": .milliliters,
        "cup": .cup, "cups": .cup,
        "tbsp": .tablespoon, "tablespoon": .tablespoon, "tablespoons": .tablespoon,
        "tsp": .teaspoon, "teaspoon": .teaspoon, "teaspoons": .teaspoon,
        "slice": .slice, "slices": .slice,
        "piece": .piece, "pieces": .piece,
        "portion": .portion, "portions": .portion
    ]

    private let numberWords: [String: Double] = [
        "a": 1, "an": 1, "one": 1, "two": 2, "three": 3, "four": 4, "five": 5,
        "six": 6, "seven": 7, "eight": 8, "nine": 9, "ten": 10,
        "half": 0.5, "quarter": 0.25, "couple": 2, "few": 3
    ]

    // MARK: - Main parse entry point

    func parse(transcript: String, availableFoods: [FoodItem]) -> [ParsedFoodEntry] {
        let lowered = transcript.lowercased()

        // Detect meal type from transcript
        let mealType = detectMealType(in: lowered)

        // Split on conjunctions/separators to handle "chicken and rice"
        let segments = splitIntoFoodSegments(lowered)

        return segments.compactMap { segment in
            parseSegment(segment, defaultMealType: mealType, foods: availableFoods)
        }
    }

    // MARK: - Meal type detection

    private func detectMealType(in text: String) -> MealEntry.MealType? {
        for (keyword, mealType) in mealKeywords {
            if text.contains(keyword) { return mealType }
        }
        // Infer from time of day
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 5..<11:  return .breakfast
        case 11..<15: return .lunch
        case 15..<18: return .snacks
        default:      return .dinner
        }
    }

    // MARK: - Segment splitting

    private func splitIntoFoodSegments(_ text: String) -> [String] {
        // Remove meal-time phrases before splitting
        var cleaned = text
        for keyword in mealKeywords.keys {
            cleaned = cleaned.replacingOccurrences(of: "for \(keyword)", with: "")
            cleaned = cleaned.replacingOccurrences(of: "at \(keyword)", with: "")
        }

        // Remove common filler phrases
        let fillers = ["i had", "i ate", "i drank", "i consumed", "i just ate",
                       "add", "log", "track", "please add", "please log"]
        for filler in fillers {
            cleaned = cleaned.replacingOccurrences(of: filler, with: "")
        }

        // Split on and/,/+/with
        let pattern = #"\s*(?:and|,|\+|with)\s*"#
        let parts = cleaned.components(separatedBy: try! NSRegularExpression(pattern: pattern))
        return parts.map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
    }

    // MARK: - Per-segment parsing

    private func parseSegment(
        _ segment: String,
        defaultMealType: MealEntry.MealType?,
        foods: [FoodItem]
    ) -> ParsedFoodEntry? {
        guard !segment.isEmpty else { return nil }

        var amount: Double = 100
        var unit: ParsedUnit = .grams
        var foodName: String = segment

        // Try to extract "200g chicken", "2 cups rice", "a banana"
        // Pattern: (number|word-number)? (unit)? (food name)
        let numberUnitPattern = #"^(\d+(?:\.\d+)?)\s*(g|gram|grams|kg|ml|milliliter|milliliters|l|liter|liters|cup|cups|tbsp|tablespoon|tablespoons|tsp|teaspoon|teaspoons|slice|slices|piece|pieces|portion|portions)?\s*(?:of\s+)?(.+)$"#

        if let match = segment.firstMatch(pattern: numberUnitPattern) {
            let numStr = match[1]
            let unitStr = match[2].lowercased()
            let name    = match[3]

            if let num = Double(numStr) {
                var parsedAmt = num
                if unitStr == "kg" { parsedAmt *= 1000 }
                if unitStr == "l"  { parsedAmt *= 1000 }
                amount = parsedAmt
                unit   = unitMap[unitStr] ?? .grams
                foodName = name
            }
        } else {
            // Try word numbers: "a banana", "two eggs", "half a cup of oats"
            let wordPattern = #"^(a|an|one|two|three|four|five|six|seven|eight|nine|ten|half|quarter|couple|few)\s*(?:(cup|cups|tbsp|tablespoon|tablespoons|tsp|teaspoon|teaspoons|slice|slices|piece|pieces|portion|portions)\s*(?:of\s+)?)?(.+)$"#

            if let match = segment.firstMatch(pattern: wordPattern) {
                let wordNum = match[1]
                let unitStr = match[2].lowercased()
                let name    = match[3]
                amount   = numberWords[wordNum] ?? 1
                unit     = unitMap[unitStr] ?? .piece
                foodName = name
            }
        }

        // Convert unit to grams
        let amountG = amount * unit.toGramsMultiplier

        // Match against known foods
        let (matched, confidence) = matchFood(foodName, from: foods)

        return ParsedFoodEntry(
            rawText: segment,
            foodName: matched?.name ?? foodName.capitalized,
            amountG: amountG,
            unit: unit,
            mealType: defaultMealType,
            matchedItem: matched,
            confidence: confidence
        )
    }

    // MARK: - Fuzzy food matching

    private func matchFood(_ query: String, from foods: [FoodItem]) -> (FoodItem?, Double) {
        let q = query.lowercased().trimmingCharacters(in: .whitespaces)
        guard !q.isEmpty else { return (nil, 0) }

        var best: FoodItem?
        var bestScore: Double = 0

        for food in foods {
            let name = food.name.lowercased()
            let score: Double

            if name == q {
                score = 1.0
            } else if name.hasPrefix(q) || q.hasPrefix(name) {
                score = 0.9
            } else if name.contains(q) {
                score = 0.8
            } else {
                // Word overlap score
                let qWords = Set(q.split(separator: " ").map(String.init))
                let nWords = Set(name.split(separator: " ").map(String.init))
                let overlap = Double(qWords.intersection(nWords).count)
                let total   = Double(qWords.union(nWords).count)
                score = total > 0 ? overlap / total : 0
            }

            if score > bestScore {
                bestScore = score
                best = food
            }
        }

        // Only return match if score is good enough
        return bestScore >= 0.4 ? (best, bestScore) : (nil, bestScore)
    }
}

// MARK: - String regex helpers

private extension String {
    func firstMatch(pattern: String) -> [String]? {
        guard let regex = try? NSRegularExpression(pattern: pattern, options: [.caseInsensitive]) else { return nil }
        let range = NSRange(startIndex..., in: self)
        guard let match = regex.firstMatch(in: self, range: range) else { return nil }

        return (0..<match.numberOfRanges).map { i in
            let r = match.range(at: i)
            guard r.location != NSNotFound, let swiftRange = Range(r, in: self) else { return "" }
            return String(self[swiftRange])
        }
    }
}

private extension String {
    func components(separatedBy regex: NSRegularExpression) -> [String] {
        let range = NSRange(startIndex..., in: self)
        var result: [String] = []
        var lastEnd = startIndex

        for match in regex.matches(in: self, range: range) {
            if let matchRange = Range(match.range, in: self) {
                result.append(String(self[lastEnd..<matchRange.lowerBound]))
                lastEnd = matchRange.upperBound
            }
        }
        result.append(String(self[lastEnd...]))
        return result
    }
}
