import Foundation

// MARK: - USDA FoodData Central response models

struct USDASearchResponse: Decodable {
    let foods: [USDAFood]
    let totalHits: Int?
}

struct USDAFood: Decodable {
    let fdcId: Int
    let description: String
    let brandOwner: String?
    let brandName: String?
    let foodNutrients: [USDANutrient]?
    let servingSize: Double?
    let servingSizeUnit: String?
    let packageWeight: String?
}

struct USDANutrient: Decodable {
    let nutrientId: Int?
    let nutrientName: String?
    let value: Double?
    let unitName: String?
}

// Open Food Facts response
struct OFFProduct: Decodable {
    let status: Int?
    let product: OFFProductDetail?
}

struct OFFProductDetail: Decodable {
    let productName: String?
    let brands: String?
    let nutriments: OFFNutriments?
    let servingSize: String?

    enum CodingKeys: String, CodingKey {
        case productName = "product_name"
        case brands
        case nutriments
        case servingSize = "serving_size"
    }
}

struct OFFNutriments: Decodable {
    let energy100g: Double?
    let proteins100g: Double?
    let carbohydrates100g: Double?
    let fat100g: Double?
    let fiber100g: Double?
    let sugars100g: Double?
    let sodium100g: Double?

    enum CodingKeys: String, CodingKey {
        case energy100g         = "energy-kcal_100g"
        case proteins100g       = "proteins_100g"
        case carbohydrates100g  = "carbohydrates_100g"
        case fat100g            = "fat_100g"
        case fiber100g          = "fiber_100g"
        case sugars100g         = "sugars_100g"
        case sodium100g         = "sodium_100g"
    }
}

// MARK: - Service

@MainActor
final class FoodDatabaseService: ObservableObject {
    static let shared = FoodDatabaseService()

    @Published var isLoading = false
    @Published var errorMessage: String?

    private let usdaBaseURL = "https://api.nal.usda.gov/fdc/v1"
    private let offBaseURL  = "https://world.openfoodfacts.org/api/v0/product"

    private var usdaApiKey: String { Constants.usdaApiKey }

    // MARK: - USDA text search

    func searchUSDA(query: String, pageSize: Int = 20) async throws -> [FoodItem] {
        guard !query.trimmingCharacters(in: .whitespaces).isEmpty else { return [] }

        var components = URLComponents(string: "\(usdaBaseURL)/foods/search")!
        components.queryItems = [
            URLQueryItem(name: "query", value: query),
            URLQueryItem(name: "pageSize", value: "\(pageSize)"),
            URLQueryItem(name: "dataType", value: "Foundation,SR Legacy,Branded"),
            URLQueryItem(name: "api_key", value: usdaApiKey)
        ]

        guard let url = components.url else { throw URLError(.badURL) }

        let (data, response) = try await URLSession.shared.data(from: url)
        guard (response as? HTTPURLResponse)?.statusCode == 200 else {
            throw URLError(.badServerResponse)
        }

        let decoded = try JSONDecoder().decode(USDASearchResponse.self, from: data)
        return decoded.foods.compactMap { usdaFoodToFoodItem($0) }
    }

    // MARK: - Barcode lookup (Open Food Facts)

    func lookupBarcode(_ barcode: String) async throws -> FoodItem? {
        let url = URL(string: "\(offBaseURL)/\(barcode).json")!
        let (data, _) = try await URLSession.shared.data(from: url)

        let decoded = try JSONDecoder().decode(OFFProduct.self, from: data)
        guard decoded.status == 1, let product = decoded.product else { return nil }

        return offProductToFoodItem(product, barcode: barcode)
    }

    // MARK: - Converters

    private func usdaFoodToFoodItem(_ food: USDAFood) -> FoodItem? {
        // USDA nutrient IDs: 1008=energy(kcal), 1003=protein, 1005=carbs, 1004=fat, 1079=fiber
        func nutrientValue(_ id: Int) -> Double {
            food.foodNutrients?.first { $0.nutrientId == id }?.value ?? 0
        }

        let calories = nutrientValue(1008)
        guard calories > 0 else { return nil }

        let servingSize = food.servingSize ?? 100.0
        let brand = food.brandOwner ?? food.brandName

        return FoodItem(
            name: food.description.capitalized,
            caloriesPer100g: calories,
            proteinPer100g: nutrientValue(1003),
            carbsPer100g: nutrientValue(1005),
            fatPer100g: nutrientValue(1004),
            fiberPer100g: nutrientValue(1079),
            brand: brand,
            fdcId: "\(food.fdcId)",
            servingSizeG: servingSize,
            servingDescription: food.servingSize != nil
                ? "\(Int(servingSize)) \(food.servingSizeUnit ?? "g")"
                : "100 g"
        )
    }

    private func offProductToFoodItem(_ product: OFFProductDetail, barcode: String) -> FoodItem? {
        let n = product.nutriments
        let calories = n?.energy100g ?? 0
        guard calories > 0 else { return nil }

        return FoodItem(
            name: product.productName ?? "Unknown",
            caloriesPer100g: calories,
            proteinPer100g: n?.proteins100g ?? 0,
            carbsPer100g: n?.carbohydrates100g ?? 0,
            fatPer100g: n?.fat100g ?? 0,
            fiberPer100g: n?.fiber100g ?? 0,
            brand: product.brands,
            barcode: barcode,
            servingSizeG: 100,
            servingDescription: product.servingSize ?? "100 g"
        )
    }
}
