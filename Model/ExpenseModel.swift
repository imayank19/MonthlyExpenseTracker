//
//  Expense.swift
//  MonthyExpenseTracker
//
//  Created by Mayank Malik on 19/02/26.
//
import Foundation

struct Expense: Identifiable, Codable {
    let id: UUID
    var title: String
    var amount: Double
    var date: Date
    var category: String

    // Convenience initializer so we can create without always giving an id
    init(
        id: UUID = UUID(),
        title: String,
        amount: Double,
        date: Date = Date(),
        category: String
    ) {
        self.id = id
        self.title = title
        self.amount = amount
        self.date = date
        self.category = category
    }
}
