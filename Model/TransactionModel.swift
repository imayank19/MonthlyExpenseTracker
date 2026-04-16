//
//  TransactionModel.swift
//  MonthyExpenseTracker
//
//  Created by Mayank Malik on 22/02/26.
//

import Foundation

struct Transaction: Identifiable, Codable {

    let id: UUID

    var title: String

    var amount: Double

    var date: Date

    var type: TransactionType

    init(
        id: UUID = UUID(),
        title: String,
        amount: Double,
        date: Date,
        type: TransactionType
    ) {

        self.id = id
        self.title = title
        self.amount = amount
        self.date = date
        self.type = type
    }
}
