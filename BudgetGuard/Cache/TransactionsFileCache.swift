import Foundation

actor LocalBudget {
    static let shared = LocalBudget()

    struct Snapshot: Codable {
        var account = BankAccount(id: 1, name: "Основной счёт", balance: 0, currency: .rub)
        var transactions: [Transaction] = []
    }

    private func fileURL() throws -> URL {
        try FileManager.default.url(for: .applicationSupportDirectory, in: .userDomainMask,
                                    appropriateFor: nil, create: true).appendingPathComponent("budget.json")
    }

    func read() throws -> Snapshot {
        do {
            return try JSONDecoder().decode(Snapshot.self, from: Data(contentsOf: fileURL()))
        } catch CocoaError.fileReadNoSuchFile {
            return Snapshot()
        }
    }

    private func write(_ snapshot: Snapshot) throws {
        try JSONEncoder().encode(snapshot).write(to: fileURL(), options: .atomic)
    }

    func update(_ account: BankAccount) throws {
        var snapshot = try read()
        snapshot.account = account
        try write(snapshot)
    }

    func save(_ transaction: Transaction, creating: Bool) throws {
        var snapshot = try read()
        let id: Int
        if creating {
            id = (snapshot.transactions.map(\.id).max() ?? 0) + 1
        } else {
            id = transaction.id
            try remove(id, from: &snapshot)
        }
        snapshot.transactions.append(Transaction(id: id, account: snapshot.account, category: transaction.category,
                                                 amount: transaction.amount, transactionDate: transaction.transactionDate,
                                                 comment: transaction.comment))
        adjust(&snapshot, by: signedAmount(transaction))
        try write(snapshot)
    }

    func delete(_ id: Int) throws {
        var snapshot = try read()
        try remove(id, from: &snapshot)
        try write(snapshot)
    }

    private func remove(_ id: Int, from snapshot: inout Snapshot) throws {
        guard let index = snapshot.transactions.firstIndex(where: { $0.id == id }) else {
            throw TransactionsService.TransactionError.transactionNotFound
        }
        let removed = snapshot.transactions.remove(at: index)
        adjust(&snapshot, by: -signedAmount(removed))
    }

    private func signedAmount(_ transaction: Transaction) -> Decimal {
        transaction.category.isIncome ? transaction.amount : -transaction.amount
    }

    private func adjust(_ snapshot: inout Snapshot, by delta: Decimal) {
        let account = snapshot.account
        snapshot.account = BankAccount(id: account.id, name: account.name, balance: account.balance + delta, currency: account.currency)
    }
}
