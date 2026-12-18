import Foundation
import Testing
@testable import BudgetGuard

struct TransactionJSONTests {
    @Test(arguments: [nil, "Комментарий"])
    func roundTrip(comment: String?) throws {
        let account = BankAccount(id: 3, name: "Счёт", balance: 500, currency: .rub)
        let category = Category(id: 7, name: "Кафе", emoji: "☕", isIncome: false)
        let transaction = Transaction(id: 4, account: account, category: category, amount: 12.75,
                                      transactionDate: Date(timeIntervalSince1970: 1000), comment: comment)
        let json = try transaction.jsonRepresentation()
        #expect(Transaction.parse(jsonObject: json) == transaction)
    }

    @Test func invalidTransaction() {
        #expect(Transaction.parse(jsonObject: ["id": 1]) == nil)
    }
}
