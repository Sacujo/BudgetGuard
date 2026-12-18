import Foundation

final class CategoriesService {
    static let localCategories = [
        Category(id: 1, name: "Зарплата", emoji: "💰", isIncome: true),
        Category(id: 2, name: "Фриланс", emoji: "💻", isIncome: true),
        Category(id: 3, name: "Инвестиции", emoji: "📈", isIncome: true),
        Category(id: 4, name: "Подарки", emoji: "🎁", isIncome: true),
        Category(id: 5, name: "Возврат долга", emoji: "↩️", isIncome: true),
        Category(id: 51, name: "Продукты", emoji: "🛒", isIncome: false),
        Category(id: 52, name: "Кафе", emoji: "☕", isIncome: false),
        Category(id: 53, name: "Транспорт", emoji: "🚗", isIncome: false),
        Category(id: 54, name: "Жильё", emoji: "🏠", isIncome: false),
        Category(id: 55, name: "Развлечения", emoji: "🎭", isIncome: false),
        Category(id: 56, name: "Одежда", emoji: "👕", isIncome: false),
        Category(id: 57, name: "Здоровье", emoji: "🏥", isIncome: false),
        Category(id: 58, name: "Образование", emoji: "📚", isIncome: false),
        Category(id: 59, name: "Подарки", emoji: "🎁", isIncome: false),
        Category(id: 60, name: "Путешествия", emoji: "✈️", isIncome: false)
    ]

    func fetchCategories() async throws -> [Category] {
        if NetworkClient.shared.usesLocalStore { return Self.localCategories }
        return try await NetworkClient.shared.request(.categories)
    }

    func fetchCategories(direction: Direction) async throws -> [Category] {
        if NetworkClient.shared.usesLocalStore { return Self.localCategories.filter { $0.direction == direction } }
        return try await NetworkClient.shared.request(.categoriesByType(isIncome: direction == .income))
    }
}
