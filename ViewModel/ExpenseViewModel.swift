import Foundation
import Combine

final class ExpenseViewModel: ObservableObject {

    @Published var expenses: [Expense] = []

    private let userDefaultsKey = "expenses_v1"

    init() {
        loadExpenses()
    }

    // MARK: - CRUD

    func addExpense(title: String, amount: Double, category: String, date: Date = Date()) {

        let newExpense = Expense(
            title: title,
            amount: amount,
            date: date,
            category: category
        )

        expenses.append(newExpense)

        sortExpenses()

        saveExpenses()
    }

    func delete(at offsets: IndexSet) {

        expenses.remove(atOffsets: offsets)

        saveExpenses()
    }

    func updateExpense(updatedExpense: Expense) {

        if let index = expenses.firstIndex(where: { $0.id == updatedExpense.id }) {

            expenses[index] = updatedExpense

            sortExpenses()

            saveExpenses()
        }
    }

    // MARK: - SORTING

    private func sortExpenses() {

        expenses = expenses.sorted { a, b in

            a.date > b.date   // descending

        }

    }

    // MARK: - Persistence

    private func saveExpenses() {

        if let data = try? JSONEncoder().encode(expenses) {

            UserDefaults.standard.set(data, forKey: userDefaultsKey)

        }

    }

    private func loadExpenses() {

        if let data = UserDefaults.standard.data(forKey: userDefaultsKey),
           let decoded = try? JSONDecoder().decode([Expense].self, from: data) {

            expenses = decoded

            sortExpenses()
        }

    }

    // MARK: - Helpers

    func total(forMonth month: Int, year: Int) -> Double {

        let cal = Calendar.current

        return expenses.reduce(0) { sum, expense in

            let comps = cal.dateComponents([.year, .month], from: expense.date)

            if comps.year == year && comps.month == month {

                return sum + expense.amount

            } else {

                return sum

            }

        }

    }

    var currentMonthTotal: Double {

        let comps = Calendar.current.dateComponents([.year, .month], from: Date())

        return total(forMonth: comps.month ?? 0, year: comps.year ?? 0)

    }

}
