//
//  TransactionEditViewModel.swift
//  BudgetGuard
//
//  Created by Igor Guryan on 12.07.2025.
//

import Foundation

enum TransactionEditState {
    case editing
    case adding
}

@MainActor
final class TransactionEditViewModel: ObservableObject {
    
    let state: TransactionEditState
    
    @Published var category: Category?
    @Published var amount: Decimal?
    @Published var transactionDate =  Date()
    @Published var comment: String = ""
    @Published private(set) var categories: [Category] = []
    @Published var amountString: String = ""
    @Published private(set) var currency: Currency = .rub
    
    
    private var transaction: Transaction?
    private let direction: Direction
    private var bankAccount: BankAccount?
    
    private let categoriesService = CategoriesService()
    private let bankAccountService = BankAccountsService()
    private let transactionsService = TransactionsService()
    
    init(_ transaction: Transaction?, direction: Direction) {
        self.direction = direction
        
        if let transaction {
            self.state = .editing
            self.transaction = transaction
            amount = transaction.amount
            amountString = transaction.amount.description
            transactionDate = transaction.transactionDate
            comment = transaction.comment ?? ""
        } else {
            self.state = .adding
        }
    }
    
    func loadData() async {
        await fetchCategories()
        await fetchAccount()
        if let transaction {
            category = transaction.category
        }
    }
    
    func saveTransaction() async throws {
        guard let category, let amount, amount > 0, let bankAccount else {
            throw CocoaError(.validationMissingMandatoryProperty)
        }
        let value = Transaction(id: transaction?.id ?? 0, account: bankAccount, category: category,
                                amount: amount, transactionDate: transactionDate, comment: comment.isEmpty ? nil : comment)
        if state == .adding {
            try await transactionsService.createTransaction(value)
        } else {
            try await transactionsService.updateTransaction(value)
        }
    }

    func deleteTransaction() async throws {
        guard let transaction else { return }
        try await transactionsService.deleteTransaction(withId: transaction.id)
    }

    func updateBalance() {
            let normalized = amountString
                .components(separatedBy: .whitespacesAndNewlines).joined()
                .replacingOccurrences(of: ",", with: ".")
            if let value = Decimal(string: normalized) {
                amountString = value.description
                amount = value
            } else {
                amountString = ""
                amount = nil
            }
        }
    
    private func fetchCategories() async {
        do {
            categories = try await categoriesService.fetchCategories(direction: direction)
        } catch {
            print("Ошибка загрузки категорий: \(error.localizedDescription)")
        }
    }
    
    private func fetchAccount() async {
        do {
            bankAccount = try await bankAccountService.fetchPrimaryAccount()
            guard let accountCurrency = bankAccount?.currency else { return }
            self.currency = accountCurrency
        } catch {
            print("Ошибка загрузки счета: \(error.localizedDescription)")
        }
    }
    
    
}
