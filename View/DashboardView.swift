//  DashboardView.swift
//  MonthyExpenseTracker

import SwiftUI

struct DashboardView: View {
    @EnvironmentObject var appVM: AppViewModel
    @State private var showingAdd = false
    @State private var showingProfile = false
    // ✅ NEW — Edit ke liye: kaunsa transaction edit ho raha hai
    // Optional isliye — nil matlab no editing, value hai to edit mode
    @State private var transactionToEdit: Transaction? = nil

    @State private var animateIn = false

            var body: some View {
                if let user = appVM.selectedUser {
                    mainDashboard(user: user)
                } else {
                    noUserView
                }
            }
    
    // default user mayank
//    var body: some View {
//        let hardcodedUser = appVM.selectedUser ?? User(name: "Mayank", loginId: "mayank", password: "mayank") // fallback as Mayank
//        mainDashboard(user: hardcodedUser)
//    }

    // MARK: - Main Dashboard
    private func mainDashboard(user: User) -> some View {
        NavigationStack {
            ZStack {
                LinearGradient(
                    colors: [Color(hex: "0F0F1A"), Color(hex: "1A1A2E")],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()

                Circle()
                    .fill(Color(hex: "6C63FF").opacity(0.12))
                    .frame(width: 300)
                    .blur(radius: 80)
                    .offset(x: 150, y: -100)

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 20) {
                        headerView(user: user)
                        balanceCard(user: user)
                        summaryRow(user: user)
                        transactionsList(user: user)
                        Spacer().frame(height: 100)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 10)
                }

                // FAB Button
                VStack {
                    Spacer()
                    HStack {
                        Spacer()
                        Button {
                            showingAdd = true
                        } label: {
                            Image(systemName: "plus")
                                .font(.system(size: 22, weight: .bold))
                                .foregroundColor(.white)
                                .frame(width: 60, height: 60)
                                .background(
                                    LinearGradient(
                                        colors: [Color(hex: "6C63FF"), Color(hex: "A78BFA")],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .clipShape(Circle())
                                .shadow(color: Color(hex: "6C63FF").opacity(0.5), radius: 15, y: 5)
                        }
                        .padding(.trailing, 24)
                        .padding(.bottom, 34)
                        .scaleEffect(animateIn ? 1 : 0)
                        .animation(.spring(response: 0.5, dampingFraction: 0.6).delay(0.6), value: animateIn)
                    }
                }
            }
            .navigationBarHidden(true)
            .onAppear { animateIn = true }

            // ✅ Add sheet — naya transaction
            .sheet(isPresented: $showingAdd) {
                AddExpenseView()
                    .environmentObject(appVM)
            }

            // ✅ Edit sheet — transaction pass karo
            // .sheet(item:) — jab transactionToEdit nil na ho tab sheet khulti hai
            // Dismiss hone pe automatically nil ho jaata hai
            .sheet(item: $transactionToEdit) { transaction in
                AddExpenseView(transactionToEdit: transaction)
                    .environmentObject(appVM)
            }
            .sheet(isPresented: $showingProfile) {
                ProfileEditView()
                    .environmentObject(appVM)
            }
        }
    }

    // MARK: - Header
    private func headerView(user: User) -> some View {
        HStack {
            ZStack {
                Circle()
                    .fill(avatarColor(for: user).opacity(0.2))
                    .frame(width: 46, height: 46)
                Text(initials(for: user))
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                    .foregroundColor(avatarColor(for: user))
            }

            VStack(alignment: .leading, spacing: 2) {
                Text("Welcome back,")
                    .font(.system(size: 12))
                    .foregroundColor(Color.white.opacity(0.4))
                Text(user.name)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
            }

            Spacer()
            
            
            // Profile edit button
            Button {
                showingProfile = true     // Profile sheet open karo
            } label: {
                Image(systemName: "person.crop.circle")
                    .font(.system(size: 16))
                    .foregroundColor(Color.white.opacity(0.4))
                    .padding(10)
                    .background(Color.white.opacity(0.07))
                    .clipShape(Circle())
            }
            
            
            Button {
                appVM.logout()
            } label: {
                Image(systemName: "rectangle.portrait.and.arrow.right")
                    .font(.system(size: 16))
                    .foregroundColor(Color.white.opacity(0.4))
                    .padding(10)
                    .background(Color.white.opacity(0.07))
                    .clipShape(Circle())
            }
        }
        .padding(.top, 10)
        .opacity(animateIn ? 1 : 0)
        .animation(.easeOut(duration: 0.5).delay(0.1), value: animateIn)
    }

    // MARK: - Balance Card
    private func balanceCard(user: User) -> some View {
        VStack(spacing: 8) {
            Text("Total Balance")
                .font(.system(size: 14))
                .foregroundColor(Color.white.opacity(0.5))

            Text("₹\(user.balance, specifier: "%.2f")")
                .font(.system(size: 40, weight: .bold, design: .rounded))
                .foregroundColor(user.balance >= 0 ? Color(hex: "43D9AD") : Color(hex: "FF6584"))

            Text("\(user.transactions.count) transactions")
                .font(.system(size: 12))
                .foregroundColor(Color.white.opacity(0.3))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 32)
        .background(
            RoundedRectangle(cornerRadius: 24)
                .fill(Color.white.opacity(0.05))
                .overlay(
                    RoundedRectangle(cornerRadius: 24)
                        .stroke(Color.white.opacity(0.1), lineWidth: 1)
                )
        )
        .shadow(
            color: (user.balance >= 0 ? Color(hex: "43D9AD") : Color(hex: "FF6584")).opacity(0.15),
            radius: 20
        )
        .opacity(animateIn ? 1 : 0)
        .offset(y: animateIn ? 0 : 20)
        .animation(.spring(response: 0.6).delay(0.2), value: animateIn)
    }

    // MARK: - Summary Row
    private func summaryRow(user: User) -> some View {
        HStack(spacing: 12) {
            summaryCard(
                title: "Income",
                amount: user.totalAmount(for: .income),
                icon: "arrow.down.circle.fill",
                color: Color(hex: "43D9AD")
            )
            summaryCard(
                title: "Expenses",
                amount: user.totalAmount(for: .expense),
                icon: "arrow.up.circle.fill",
                color: Color(hex: "FF6584")
            )
        }
        .opacity(animateIn ? 1 : 0)
        .offset(y: animateIn ? 0 : 20)
        .animation(.spring(response: 0.6).delay(0.3), value: animateIn)
    }

    private func summaryCard(title: String, amount: Double, icon: String, color: Color) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 24))
                .foregroundColor(color)
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 12))
                    .foregroundColor(Color.white.opacity(0.4))
                Text("₹\(amount, specifier: "%.2f")")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(.white)
            }
            Spacer()
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 18)
                .fill(color.opacity(0.08))
                .overlay(
                    RoundedRectangle(cornerRadius: 18)
                        .stroke(color.opacity(0.2), lineWidth: 1)
                )
        )
        .frame(maxWidth: .infinity)
    }

    // MARK: - Transactions List
    private func transactionsList(user: User) -> some View {
        let sorted = user.transactions.sorted { $0.date > $1.date }

        return VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Transactions")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(.white)
                Spacer()
                if !sorted.isEmpty {
                    Text("\(sorted.count)")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(Color(hex: "6C63FF"))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(Color(hex: "6C63FF").opacity(0.15))
                        .cornerRadius(10)
                }
            }

            if sorted.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "tray.fill")
                        .font(.system(size: 36))
                        .foregroundColor(Color.white.opacity(0.15))
                    Text("No transactions yet")
                        .font(.system(size: 15))
                        .foregroundColor(Color.white.opacity(0.3))
                    Text("Tap + to add your first one")
                        .font(.system(size: 13))
                        .foregroundColor(Color.white.opacity(0.2))
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 40)
            } else {
                // swipeActions sirf List ke andar kaam karti hai
                List {
                    ForEach(Array(sorted.enumerated()), id: \.element.id) { index, transaction in
                        TransactionRowView(transaction: transaction)
                            .opacity(animateIn ? 1 : 0)
                            .offset(y: animateIn ? 0 : 15)
                            .animation(
                                .spring(response: 0.5).delay(0.4 + Double(index) * 0.06),
                                value: animateIn
                            )
                            // Tap = Edit
                            .onTapGesture {
                                transactionToEdit = transaction
                            }
                            // Right swipe = Delete
                            .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                Button(role: .destructive) {
                                    deleteTransaction(id: transaction.id)
                                } label: {
                                    Label("Delete", systemImage: "trash")
                                }
                            }
                            // Left swipe = Edit
                            .swipeActions(edge: .leading, allowsFullSwipe: false) {
                                Button {
                                    transactionToEdit = transaction
                                } label: {
                                    Label("Edit", systemImage: "pencil")
                                }
                                .tint(Color(hex: "6C63FF"))
                            }
                            .listRowBackground(Color.clear)
                            .listRowSeparator(.hidden)
                            .listRowInsets(EdgeInsets(top: 4, leading: 0, bottom: 4, trailing: 0))
                    }
                }
                .frame(height: CGFloat(sorted.count) * 80)
                .listStyle(.plain)
                .scrollContentBackground(.hidden)
                .scrollDisabled(true)
            }
        }
        .opacity(animateIn ? 1 : 0)
        .animation(.easeOut(duration: 0.4).delay(0.35), value: animateIn)
    }

    // MARK: - No User fallback
    private var noUserView: some View {
        ZStack {
            Color(hex: "0F0F1A").ignoresSafeArea()
            VStack(spacing: 12) {
                Image(systemName: "person.crop.circle.badge.exclamationmark")
                    .font(.system(size: 50))
                    .foregroundColor(Color.white.opacity(0.2))
                Text("No user selected")
                    .foregroundColor(Color.white.opacity(0.4))
            }
        }
    }

    // MARK: - Delete
    private func deleteTransaction(id: UUID) {
        guard let userIndex = appVM.users.firstIndex(where: {
            $0.id == appVM.selectedUser?.id
        }) else { return }

        appVM.users[userIndex].transactions.removeAll { $0.id == id }
        appVM.selectedUser = appVM.users[userIndex]
        appVM.saveUsersIfNeeded()

        // Firestore se bhi delete karo
        appVM.deleteTransactionFromFirestore(id: id)
    }
    }

    // MARK: - Avatar Helpers
    private func avatarColor(for user: User) -> Color {
        let colors: [Color] = [
            Color(hex: "6C63FF"), Color(hex: "FF6584"),
            Color(hex: "43D9AD"), Color(hex: "F7B731"), Color(hex: "FF5E57")
        ]
        return colors[abs(user.name.hashValue) % colors.count]
    }

    private func initials(for user: User) -> String {
        let parts = user.name.split(separator: " ")
        if parts.count >= 2 {
            return String(parts[0].prefix(1) + parts[1].prefix(1)).uppercased()
        }
        return String(user.name.prefix(2)).uppercased()
    }


// MARK: - Transaction Row
struct TransactionRowView: View {
    let transaction: Transaction

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(transaction.type == .income
                          ? Color(hex: "43D9AD").opacity(0.15)
                          : Color(hex: "FF6584").opacity(0.15))
                    .frame(width: 44, height: 44)
                Image(systemName: transaction.type == .income ? "arrow.down" : "arrow.up")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(transaction.type == .income
                                     ? Color(hex: "43D9AD") : Color(hex: "FF6584"))
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(transaction.title)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(.white)
                Text(transaction.date.formatted(date: .abbreviated, time: .omitted))
                    .font(.system(size: 12))
                    .foregroundColor(Color.white.opacity(0.35))
            }

            Spacer()

            Text("\(transaction.type == .income ? "+" : "-")₹\(transaction.amount, specifier: "%.2f")")
                .font(.system(size: 15, weight: .bold))
                .foregroundColor(transaction.type == .income
                                 ? Color(hex: "43D9AD") : Color(hex: "FF6584"))
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white.opacity(0.04))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.white.opacity(0.07), lineWidth: 1)
                )
        )
    }
}

#Preview {
    DashboardView()
        .environmentObject(AppViewModel())
}
