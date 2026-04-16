
//  Created by Mayank Malik on 26/02/26.
////  WelcomeView.swift
//  MonthyExpenseTracker

import SwiftUI

struct WelcomeView: View {

    @EnvironmentObject var appVM: AppViewModel
    @State private var showSignUp = false
    @State private var animateIn = false
    @State private var userToDelete: User? = nil
    @State private var deletePassword = ""

    var body: some View {
        NavigationStack {
            ZStack {
                // Background gradient
                LinearGradient(
                    colors: [Color(hex: "0F0F1A"), Color(hex: "1A1A2E")],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()

                // Decorative circle
                Circle()
                    .fill(Color(hex: "6C63FF").opacity(0.15))
                    .frame(width: 350, height: 350)
                    .blur(radius: 60)
                    .offset(x: 100, y: -200)

                VStack(spacing: 0) {

                    // Header
                    VStack(spacing: 8) {
                        Image(systemName: "chart.pie.fill")
                            .font(.system(size: 44))
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [Color(hex: "6C63FF"), Color(hex: "A78BFA")],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .scaleEffect(animateIn ? 1 : 0.5)
                            .opacity(animateIn ? 1 : 0)
                            .animation(.spring(response: 0.6, dampingFraction: 0.7).delay(0.1), value: animateIn)

                        Text("ExpenseTracker")
                            .font(.system(size: 28, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                            .opacity(animateIn ? 1 : 0)
                            .offset(y: animateIn ? 0 : 10)
                            .animation(.easeOut(duration: 0.5).delay(0.2), value: animateIn)

                        Text("Select your profile to continue")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(Color.white.opacity(0.45))
                            .opacity(animateIn ? 1 : 0)
                            .animation(.easeOut(duration: 0.5).delay(0.3), value: animateIn)
                    }
                    .padding(.top, 60)
                    .padding(.bottom, 40)

                    // Users list
                    if appVM.users.isEmpty {
                        Spacer()
                        VStack(spacing: 12) {
                            Image(systemName: "person.3.fill")
                                .font(.system(size: 40))
                                .foregroundColor(Color.white.opacity(0.2))
                            Text("No profiles yet")
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(Color.white.opacity(0.3))
                        }
                        Spacer()
                    } else {
                        List {
                            ForEach(appVM.users) { user in
                                UserCardView(user: user)
                                    .onTapGesture {
                                        appVM.selectUser(user)
                                    }
                                    .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                                        Button(role: .destructive) {
                                            userToDelete = user
                                        } label: {
                                            Label("Delete", systemImage: "trash")
                                        }
                                    }
                                    .listRowBackground(Color.clear)
                                    .listRowSeparator(.hidden)
                                    .listRowInsets(EdgeInsets(top: 6, leading: 24, bottom: 6, trailing: 24))
                            }
                        }
                        .listStyle(.plain)
                        .scrollContentBackground(.hidden)
                    }

                    Spacer()

                    // Sign Up Button
                    Button {
                        showSignUp = true
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: "plus.circle.fill")
                            Text("Create New Profile")
                                .fontWeight(.semibold)
                        }
                        .font(.system(size: 16))
                        .foregroundColor(Color(hex: "6C63FF"))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(Color(hex: "6C63FF").opacity(0.12))
                        .cornerRadius(16)
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(Color(hex: "6C63FF").opacity(0.3), lineWidth: 1)
                        )
                    }
                    .padding(.horizontal, 24)
                    .padding(.bottom, 40)
                    .opacity(animateIn ? 1 : 0)
                    .animation(.easeOut(duration: 0.5).delay(0.5), value: animateIn)
                }
            }
            .onAppear { animateIn = true }
            .alert("Want to delete the profile", isPresented: Binding(
                get: { userToDelete != nil },
                set: { if !$0 { userToDelete = nil } }
            )) {
                SecureField("Fill the Password", text: $deletePassword)
                Button("Delete", role: .destructive) {
                    if let user = userToDelete {
                        appVM.deleteUser(password: deletePassword) { success in
                            if success {
                                appVM.deleteLocalUser(user: user)
                            }
                            userToDelete = nil
                            deletePassword = ""
                        }
                    }
                }
                Button("Cancel", role: .cancel) {
                    userToDelete = nil
                    deletePassword = ""
                }
            } message: {
                Text("\(userToDelete?.name ?? "")  profile will be permanently deleted")
            }
            .navigationDestination(isPresented: $showSignUp) {
                SignUpScreen().environmentObject(appVM)
            }
            .navigationDestination(isPresented: Binding(
                get: { appVM.loginUser != nil },
                set: { if !$0 { appVM.loginUser = nil } }
            )) {
                LoginView().environmentObject(appVM)
            }
        }
    }
}

// MARK: - User Card
struct UserCardView: View {
    let user: User

    var avatarColor: Color {
        let colors: [Color] = [
            Color(hex: "6C63FF"), Color(hex: "FF6584"),
            Color(hex: "43D9AD"), Color(hex: "F7B731"),
            Color(hex: "FF5E57")
        ]
        let index = abs(user.name.hashValue) % colors.count
        return colors[index]
    }

    var initials: String {
        let parts = user.name.split(separator: " ")
        if parts.count >= 2 {
            return String(parts[0].prefix(1) + parts[1].prefix(1)).uppercased()
        }
        return String(user.name.prefix(2)).uppercased()
    }

    var body: some View {
        HStack(spacing: 16) {
            // Avatar
            ZStack {
                Circle()
                    .fill(avatarColor.opacity(0.2))
                    .frame(width: 52, height: 52)
                Circle()
                    .stroke(avatarColor.opacity(0.4), lineWidth: 1.5)
                    .frame(width: 52, height: 52)
                Text(initials)
                    .font(.system(size: 18, weight: .bold, design: .rounded))
                    .foregroundColor(avatarColor)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(user.name)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                Text(user.loginId)
                    .font(.system(size: 13))
                    .foregroundColor(Color.white.opacity(0.4))
            }

            Spacer()

            Image(systemName: "chevron.right")
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(Color.white.opacity(0.25))
        }
        .padding(16)
        .background(Color.white.opacity(0.05))
        .cornerRadius(16)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.white.opacity(0.08), lineWidth: 1)
        )
    }
}
#Preview {
    WelcomeView()
        .environmentObject(AppViewModel())
}

