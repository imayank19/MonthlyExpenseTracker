////
////  ExpenseListView.swift
////  MonthyExpenseTracker
////
////  Created by Mayank Malik on 19/02/26.
////
//
//import SwiftUI
//
//struct ExpenseListView: View {
//    @StateObject private var viewModel = ExpenseViewModel()
//    @State private var showingAdd = false
//    @State private var showingEdit = false
//    @State private var selectedExpense: Expense? = nil
//
//    
//    // Formatters
//    private var amountFormatter: NumberFormatter {
//        let f = NumberFormatter()
//        f.numberStyle = .currency
//        f.currencySymbol = "₹"
//        f.maximumFractionDigits = 2
//        return f
//    }
//
//    private var dateFormatter: DateFormatter {
//        let f = DateFormatter()
//        f.dateStyle = .medium
//        return f
//    }
//
//    var body: some View {
//        NavigationStack {
//            VStack(spacing: 12) {
//                // Monthly total
//                HStack {
//                    let comps = Calendar.current.dateComponents([.year, .month], from: Date())
//                    Text("\(monthName(for: comps.month ?? 0)) - Total: \(amountString(viewModel.currentMonthTotal))")
//                        .font(.title2)
//                        .bold()
//                    Spacer()
//                    Button(action: { showingAdd = true }) {
//                        Image(systemName: "plus.circle.fill")
//                            .font(.title)
//                    }
//                    .buttonStyle(.plain)
//                }
//                .padding(.horizontal)
//
//                List {
//                    ForEach(viewModel.expenses) { expense in
//                        HStack {
//                            VStack(alignment: .leading) {
//                                Text(expense.title).font(.headline)
//                                Text(expense.category).font(.caption)
//                            }
//                            Spacer()
//                            VStack(alignment: .trailing) {
//                                Text(amountString(expense.amount))
//                                    .font(.subheadline)
//                                Text(dateFormatter.string(from: expense.date))
//                                    .font(.caption)
//                            }
//                        }
//                        .padding(.vertical, 6)
//                        .contentShape(Rectangle())   // makes full row tappable
//                        .onTapGesture {
//
//                            selectedExpense = expense
//                            showingEdit = true
//
//                        }
//                        
//                    }
//                    .onDelete(perform: viewModel.delete)
//                }
//            }
//            .navigationTitle("My Expenses")
//            
//            .sheet(isPresented: $showingAdd) {
//
//         //       AddExpenseView(viewModel: viewModel)
//
//            }
//// edit functionality added
//            .sheet(isPresented: $showingEdit) {
//
//                if let expense = selectedExpense {
//
//                    AddExpenseView(
//                        viewModel: viewModel,
//                        expenseToEdit: expense
//                    )
//                }
//            }
//
//        }
//    }
//
//    // Helper: format amount using formatter
//    private func amountString(_ value: Double) -> String {
//        amountFormatter.string(from: NSNumber(value: value)) ?? "₹0"
//    }
//
//    // Helper: month name from month number
//    private func monthName(for month: Int) -> String {
//        DateFormatter().monthSymbols[safe: month - 1] ?? "Month"
//    }
//}
//
//// Safe subscript for monthSymbols
//extension Collection {
//    subscript(safe index: Index) -> Element? {
//        return indices.contains(index) ? self[index] : nil
//    }
//}
//
//#Preview {
//    ExpenseListView()
//}
