//  AddExpenseView.swift
//  MonthyExpenseTracker

import SwiftUI

// Yeh view AppViewModel se directly kaam karta hai
// ExpenseViewModel ki zaroorat nahi ab
struct AddExpenseView: View {

    @EnvironmentObject var appVM: AppViewModel
    @Environment(\.dismiss) var dismiss

    // Form fields ke liye @State
    @State private var title = ""
    @State private var amountText = ""
    @State private var selectedType: TransactionType = .expense
    @State private var date = Date()
    @State private var animateIn = false
    var transactionToEdit: Transaction? = nil

    // Save button tab enable hoga jab title aur valid amount ho
    private var canSave: Bool {
        !title.trimmingCharacters(in: .whitespaces).isEmpty &&
        Double(amountText) != nil &&
        (Double(amountText) ?? 0) > 0
    }

    var body: some View {
        ZStack {
            // Same dark theme — consistent UI
            LinearGradient(
                colors: [Color(hex: "0F0F1A"), Color(hex: "1A1A2E")],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            // Decorative glow
            Circle()
                .fill(selectedType == .income
                      ? Color(hex: "43D9AD").opacity(0.12)
                      : Color(hex: "FF6584").opacity(0.12))
                .frame(width: 300)
                .blur(radius: 80)
                .offset(x: 120, y: 200)
                // Glow color type ke saath change hoga
                .animation(.easeInOut(duration: 0.4), value: selectedType)

            VStack(spacing: 0) {

                // MARK: Header
                HStack {
                    Button {
                        dismiss() // sheet band karo
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(Color.white.opacity(0.4))
                            .padding(10)
                            .background(Color.white.opacity(0.07))
                            .clipShape(Circle())
                    }

                    Spacer()

                    Text(transactionToEdit == nil ? "Add Transaction" : "Edit Transaction")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundColor(.white)

                    Spacer()

                    // Balance ke liye invisible spacer (center alignment)
                    Color.clear.frame(width: 36, height: 36)
                }
                .padding(.horizontal, 24)
                .padding(.top, 24)
                .opacity(animateIn ? 1 : 0)
                .animation(.easeOut.delay(0.1), value: animateIn)

                Spacer().frame(height: 32)

                // MARK: Income / Expense Toggle
                // Segmented control — user choose kare ki income hai ya expense
                HStack(spacing: 0) {
                    ForEach([TransactionType.income, TransactionType.expense], id: \.self) { type in
                        Button {
                            withAnimation(.spring(response: 0.3)) {
                                selectedType = type
                            }
                        } label: {
                            Text(type == .income ? "Income" : "Expense")
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundColor(selectedType == type ? .white : Color.white.opacity(0.35))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .background(
                                    // Selected tab ko highlight karo
                                    selectedType == type ?
                                    (type == .income
                                     ? Color(hex: "43D9AD").opacity(0.25)
                                     : Color(hex: "FF6584").opacity(0.25))
                                    : Color.clear
                                )
                                .cornerRadius(12)
                        }
                    }
                }
                .padding(4)
                .background(Color.white.opacity(0.06))
                .cornerRadius(14)
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(Color.white.opacity(0.08), lineWidth: 1)
                )
                .padding(.horizontal, 24)
                .opacity(animateIn ? 1 : 0)
                .offset(y: animateIn ? 0 : 15)
                .animation(.spring(response: 0.5).delay(0.15), value: animateIn)

                Spacer().frame(height: 28)

                // MARK: Form Fields
                VStack(spacing: 14) {

                    // Title field
                    fieldView(
                        icon: "text.alignleft",
                        placeholder: "Title (e.g. Salary, Groceries)"
                    ) {
                        TextField("", text: $title)
                            .font(.system(size: 15))
                            .foregroundColor(.white)
                    }

                    // Amount field
                    // Numeric keyboard + sirf numbers allow karo
                    fieldView(
                        icon: "indianrupeesign",
                        placeholder: "Amount"
                    ) {
                        TextField("0.00", text: $amountText)
                            .font(.system(size: 15))
                            .foregroundColor(.white)
                            .keyboardType(.decimalPad) // numeric keyboard
                            .onChange(of: amountText) { newValue in
                                // Sirf numbers aur ek dot allow karo
                                let filtered = newValue.filter { "0123456789.".contains($0) }
                                if filtered != newValue { amountText = filtered }
                            }
                    }

                    // Date picker
                    fieldView(icon: "calendar", placeholder: "Date") {
                        DatePicker(
                            "",
                            selection: $date,
                            displayedComponents: .date
                        )
                        .labelsHidden()
                        // Dark theme mein white color
                        .colorScheme(.dark)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
                .padding(.horizontal, 24)
                .opacity(animateIn ? 1 : 0)
                .offset(y: animateIn ? 0 : 20)
                .animation(.spring(response: 0.5).delay(0.2), value: animateIn)

                Spacer()

                // MARK: Save Button
                Button {
                    saveTransaction()
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "checkmark.circle.fill")
                        Text("Save Transaction")
                            .fontWeight(.bold)
                    }
                    .font(.system(size: 16))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(
                        // canSave false ho to grey, true ho to colored
                        canSave ?
                        LinearGradient(
                            colors: selectedType == .income
                            ? [Color(hex: "43D9AD"), Color(hex: "6C63FF")]
                            : [Color(hex: "FF6584"), Color(hex: "6C63FF")],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                        : LinearGradient(
                            colors: [Color.gray.opacity(0.3), Color.gray.opacity(0.3)],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .cornerRadius(16)
                    .shadow(
                        color: canSave
                        ? (selectedType == .income
                           ? Color(hex: "43D9AD") : Color(hex: "FF6584")).opacity(0.3)
                        : .clear,
                        radius: 12, y: 6
                    )
                    .animation(.easeInOut(duration: 0.2), value: canSave)
                    .animation(.easeInOut(duration: 0.2), value: selectedType)
                }
                .disabled(!canSave)
                .padding(.horizontal, 24)
                .padding(.bottom, 40)
                .opacity(animateIn ? 1 : 0)
                .animation(.easeOut.delay(0.35), value: animateIn)
            }
        }
        .onAppear {
            animateIn = true

            // ✅ Edit mode — existing values se fields fill karo
            if let t = transactionToEdit {
                title      = t.title
                amountText = String(t.amount)
                selectedType = t.type
                date       = t.date
            }
        }
    }

    // MARK: - Reusable field wrapper
    // Icon + placeholder + content — same style for all fields
    @ViewBuilder
    private func fieldView<Content: View>(
        icon: String,
        placeholder: String,
        @ViewBuilder content: () -> Content
    ) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 14))
                .foregroundColor(Color.white.opacity(0.35))
                .frame(width: 20)
            content()
        }
        .padding(16)
        .background(Color.white.opacity(0.06))
        .cornerRadius(14)
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(Color.white.opacity(0.09), lineWidth: 1)
        )
    }

    // MARK: - Save Logic
    private func saveTransaction() {
        guard let amount = Double(amountText),
              let userIndex = appVM.users.firstIndex(where: {
                  $0.id == appVM.selectedUser?.id
              }) else { return }

        if let existing = transactionToEdit {
            // Edit mode
            if let tIndex = appVM.users[userIndex].transactions.firstIndex(where: {
                $0.id == existing.id
            }) {
                appVM.users[userIndex].transactions[tIndex].title  = title.trimmingCharacters(in: .whitespaces)
                appVM.users[userIndex].transactions[tIndex].amount = amount
                appVM.users[userIndex].transactions[tIndex].type   = selectedType
                appVM.users[userIndex].transactions[tIndex].date   = date

                // Firestore mein bhi update karo
                appVM.saveTransactionToFirestore(appVM.users[userIndex].transactions[tIndex])
            }
        } else {
            // Add mode
            let newTransaction = Transaction(
                title: title.trimmingCharacters(in: .whitespaces),
                amount: amount,
                date: date,
                type: selectedType
            )
            appVM.users[userIndex].transactions.append(newTransaction)

            // Firestore mein bhi save karo
            appVM.saveTransactionToFirestore(newTransaction)
        }

        appVM.selectedUser = appVM.users[userIndex]
        appVM.saveUsersIfNeeded()
        dismiss()
    }
}

#Preview {
    AddExpenseView()
        .environmentObject(AppViewModel())
}
