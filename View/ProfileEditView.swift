//
//  ProfileEditView.swift
//  MonthyExpenseTracker
//
//  Created by Mayank Malik on 04/04/26.
//

import SwiftUI

struct ProfileEditView: View {

    @EnvironmentObject var appVM: AppViewModel
    @Environment(\.dismiss) var dismiss

    @State private var newName = ""
    @State private var newEmail = ""
    @State private var currentPassword = ""
    @State private var newPassword = ""
    @State private var confirmNewPassword = ""
    @State private var deletePassword = ""

    @State private var showDeleteConfirm = false
    @State private var successMessage = ""
    @State private var animateIn = false

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(hex: "0F0F1A"), Color(hex: "1A1A2E")],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 24) {
                    Spacer().frame(height: 10)

                    // Header
                    HStack {
                        Button { dismiss() } label: {
                            Image(systemName: "xmark")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(Color.white.opacity(0.4))
                                .padding(10)
                                .background(Color.white.opacity(0.07))
                                .clipShape(Circle())
                        }
                        Spacer()
                        Text("Edit Profile")
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundColor(.white)
                        Spacer()
                        Color.clear.frame(width: 36, height: 36)
                    }
                    .padding(.horizontal, 24)

                    // Success / Error message
                    if !successMessage.isEmpty {
                        HStack {
                            Image(systemName: "checkmark.circle.fill")
                            Text(successMessage)
                                .font(.system(size: 13))
                        }
                        .foregroundColor(Color(hex: "43D9AD"))
                        .padding(.horizontal, 24)
                    }

                    if !appVM.errorMessage.isEmpty {
                        HStack {
                            Image(systemName: "exclamationmark.circle.fill")
                            Text(appVM.errorMessage)
                                .font(.system(size: 13))
                        }
                        .foregroundColor(Color(hex: "FF6584"))
                        .padding(.horizontal, 24)
                    }

                    // MARK: - Naam change
                    sectionCard(title: "Change Name") {
                        CustomField(icon: "person.fill", placeholder: "New name", text: $newName)
                        actionButton(
                            title: "Update Name",
                            color: Color(hex: "6C63FF"),
                            disabled: newName.trimmingCharacters(in: .whitespaces).isEmpty
                        ) {
                            appVM.errorMessage = ""
                            successMessage = ""
                            appVM.updateUserName(newName: newName.trimmingCharacters(in: .whitespaces)) { success in
                                if success {
                                    successMessage = "Name updated!"
                                    newName = ""
                                }
                            }
                        }
                    }

                    // MARK: - Email change
                    sectionCard(title: "Change Email") {
                        CustomField(icon: "at", placeholder: "New email", text: $newEmail)
                            .autocapitalization(.none)
                            .keyboardType(.emailAddress)
                        CustomField(icon: "lock.fill", placeholder: "Current password", text: $currentPassword, isSecure: true)
                        actionButton(
                            title: "Update Email",
                            color: Color(hex: "43D9AD"),
                            disabled: newEmail.isEmpty || currentPassword.isEmpty
                        ) {
                            appVM.errorMessage = ""
                            successMessage = ""
                            appVM.updateEmail(newEmail: newEmail, password: currentPassword) { success in
                                if success {
                                    successMessage = "Verification email sent!"
                                    newEmail = ""
                                    currentPassword = ""
                                }
                            }
                        }
                    }

                    // MARK: - Password change
                    sectionCard(title: "Change Password") {
                        CustomField(icon: "lock.fill", placeholder: "Current password", text: $currentPassword, isSecure: true)
                        CustomField(icon: "lock.rotation", placeholder: "New password (min 6)", text: $newPassword, isSecure: true)
                        CustomField(icon: "lock.rotation", placeholder: "Confirm new password", text: $confirmNewPassword, isSecure: true)
                        actionButton(
                            title: "Update Password",
                            color: Color(hex: "F7B731"),
                            disabled: currentPassword.isEmpty || newPassword.count < 6 || newPassword != confirmNewPassword
                        ) {
                            appVM.errorMessage = ""
                            successMessage = ""
                            appVM.updatePassword(currentPassword: currentPassword, newPassword: newPassword) { success in
                                if success {
                                    successMessage = "Password updated!"
                                    currentPassword = ""
                                    newPassword = ""
                                    confirmNewPassword = ""
                                }
                            }
                        }
                    }

                    // MARK: - Delete account
                    sectionCard(title: "Delete Account") {
                        Text("Yeh action permanent hai — saara data delete ho jaayega.")
                            .font(.system(size: 13))
                            .foregroundColor(Color.white.opacity(0.4))

                        CustomField(icon: "lock.fill", placeholder: "Enter password to confirm", text: $deletePassword, isSecure: true)

                        actionButton(
                            title: "Delete My Account",
                            color: Color(hex: "FF6584"),
                            disabled: deletePassword.isEmpty
                        ) {
                            showDeleteConfirm = true
                        }
                    }

                    Spacer().frame(height: 40)
                }
                .opacity(animateIn ? 1 : 0)
                .offset(y: animateIn ? 0 : 20)
                .animation(.easeOut(duration: 0.4), value: animateIn)
            }
        }
        .onAppear {
            animateIn = true
            appVM.errorMessage = ""
            // Current naam prefill karo
            newName = appVM.selectedUser?.name ?? ""
        }
        .alert("Account Delete karna chahte ho?", isPresented: $showDeleteConfirm) {
            Button("Delete", role: .destructive) {
                appVM.deleteUser(password: deletePassword) { success in
                    if success { dismiss() }
                }
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Saara data permanently delete ho jaayega.")
        }
    }

    // MARK: - Section card helper
    @ViewBuilder
    private func sectionCard<Content: View>(title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(title)
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(Color.white.opacity(0.5))
                .padding(.horizontal, 4)

            VStack(spacing: 12) {
                content()
            }
        }
        .padding(.horizontal, 24)
    }

    // MARK: - Action button helper
    @ViewBuilder
    private func actionButton(title: String, color: Color, disabled: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(disabled ? Color.gray.opacity(0.3) : color.opacity(0.85))
                .cornerRadius(12)
        }
        .disabled(disabled)
    }
}

#Preview {
    ProfileEditView()
        .environmentObject(AppViewModel())
}
