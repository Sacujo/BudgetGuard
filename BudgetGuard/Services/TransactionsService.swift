import Foundation

final class TransactionsService {
    private let client = NetworkClient.shared

    func fetchTransactions(from startDate: Date, to endDate: Date) async throws -> [Transaction] {
        let account = try await BankAccountsService().fetchPrimaryAccount()
        return try await fetchTransactions(accountId: account.id, from: startDate, to: endDate)
    }

    func fetchTransactions(accountId: Int, from startDate: Date, to endDate: Date) async throws -> [Transaction] {
        if client.usesLocalStore {
            return try await LocalBudget.shared.read().transactions.filter {
                $0.account.id == accountId && $0.transactionDate >= startDate && $0.transactionDate <= endDate
            }.sorted { $0.transactionDate > $1.transactionDate }
        }
        let response: [TransactionResponseDTO] = try await client.request(.transactionsPeriod(accountId: accountId, startDate: startDate, endDate: endDate))
        let transactions = response.map { $0.toDomain() }
        return transactions.filter {
            $0.transactionDate >= startDate && $0.transactionDate <= endDate
        }.sorted {
            $0.transactionDate > $1.transactionDate
        }
    }
    
    func createTransaction(_ transaction: Transaction) async throws {
        if client.usesLocalStore { return try await LocalBudget.shared.save(transaction, creating: true) }
        let body = CreateTransactionRequest(from: transaction)
        _ = try await client.request(.createTransaction, body: body, responseType: EmptyBody.self)
    }
    
    
    func updateTransaction(_ transaction: Transaction) async throws {
        if client.usesLocalStore { return try await LocalBudget.shared.save(transaction, creating: false) }
        
        let body = UpdateTransactionRequest(from: transaction)
        _ = try await client.request(.updateTransaction(id: transaction.id), body: body, responseType: EmptyBody.self)
        
        
    }
    
    func deleteTransaction(withId id: Int) async throws {
        if client.usesLocalStore { return try await LocalBudget.shared.delete(id) }
        try await client.request(.deleteTransaction(id: id), responseType: EmptyBody.self)
        
    }
    
    enum TransactionError: Error {
        case transactionNotFound
        case invalidPeriod
    }
}
