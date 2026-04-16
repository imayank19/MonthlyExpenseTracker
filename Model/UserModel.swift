//
//  UserModel.swift
//  MonthyExpenseTracker
//
//  Created by Mayank Malik on 22/02/26.
//

import Foundation

struct User: Identifiable, Codable {

    let id: UUID

    var name: String

    var transactions: [Transaction]
    
     var loginId: String
     
     var password: String


    init(
        id: UUID = UUID(),
        name: String,
        transactions: [Transaction] = [],
        loginId: String,
        password: String
    ) {

        self.id = id
        self.name = name
        self.transactions = transactions
        self.loginId = loginId
        self.password = password
    }
    
    var balance: Double {

        let income = transactions
            .filter { $0.type == TransactionType.income }
            .reduce(0) { $0 + $1.amount }

        let expense = transactions
            .filter { $0.type == TransactionType.expense }
            .reduce(0) { $0 + $1.amount }

        return income - expense
    }
    
    func totalAmount(for type: TransactionType) -> Double {

        let total = transactions
            .filter { $0.type == type }
            .reduce(0) { $0 + $1.amount }

        return total
    }

    
}
