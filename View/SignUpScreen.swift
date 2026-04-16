import SwiftUI

struct SignUpScreen: View {

    @EnvironmentObject var appVM: AppViewModel
    @Environment(\.dismiss) var dismiss

    @State private var name = ""
    @State private var loginId = ""
    @State private var password = ""
    @State private var confirmPassword = ""
    @State private var animateIn = false

    var isFormValid: Bool {
        !name.isEmpty && !loginId.isEmpty &&
        password.count >= 6 && password == confirmPassword
    }

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(hex: "0F0F1A"), Color(hex: "1A1A2E")],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            Circle()
                .fill(Color(hex: "43D9AD").opacity(0.1))
                .frame(width: 300)
                .blur(radius: 80)
                .offset(x: 120, y: 250)

            ScrollView {
                VStack(spacing: 0) {
                    Spacer().frame(height: 50)

                    // Header
                    VStack(spacing: 8) {
                        ZStack {
                            Circle()
                                .fill(Color(hex: "43D9AD").opacity(0.15))
                                .frame(width: 72, height: 72)
                            Image(systemName: "person.badge.plus.fill")
                                .font(.system(size: 30))
                                .foregroundColor(Color(hex: "43D9AD"))
                        }
                        .scaleEffect(animateIn ? 1 : 0.6)
                        .animation(.spring(response: 0.5).delay(0.1), value: animateIn)

                        Text("Create Profile")
                            .font(.system(size: 26, weight: .bold, design: .rounded))
                            .foregroundColor(.white)

                        Text("Set up your personal expense tracker")
                            .font(.system(size: 14))
                            .foregroundColor(Color.white.opacity(0.4))
                    }
                    .opacity(animateIn ? 1 : 0)
                    .animation(.easeOut.delay(0.15), value: animateIn)

                    Spacer().frame(height: 40)

                    // Form
                    VStack(spacing: 14) {
                        CustomField(icon: "person.fill", placeholder: "Full Name", text: $name)
                        CustomField(icon: "at", placeholder: "Email (e.g. you@gmail.com)", text: $loginId)
                            .autocapitalization(.none)
                            .keyboardType(.emailAddress)
                        CustomField(icon: "lock.fill", placeholder: "Password (min 6 chars)", text: $password, isSecure: true)
                        CustomField(icon: "lock.rotation", placeholder: "Confirm Password", text: $confirmPassword, isSecure: true)

                        // Error message
                        if !appVM.errorMessage.isEmpty {
                            HStack {
                                Image(systemName: "exclamationmark.circle.fill")
                                Text(appVM.errorMessage)
                                    .font(.system(size: 13))
                                Spacer()
                            }
                            .foregroundColor(Color(hex: "FF6584"))
                        }

                        // Signup button
                        Button {
                            handleSignUp()
                        } label: {
                            ZStack {
                                Text("Create Account")
                                    .font(.system(size: 16, weight: .bold))
                                    .foregroundColor(.white)
                                    .opacity(appVM.isLoading ? 0 : 1)

                                if appVM.isLoading {
                                    ProgressView()
                                        .tint(.white)
                                }
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(
                                LinearGradient(
                                    colors: isFormValid
                                        ? [Color(hex: "43D9AD"), Color(hex: "6C63FF")]
                                        : [Color.gray.opacity(0.3), Color.gray.opacity(0.3)],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .cornerRadius(14)
                        }
                        .disabled(!isFormValid || appVM.isLoading)
                        .animation(.easeInOut(duration: 0.2), value: isFormValid)
                    }
                    .padding(.horizontal, 28)
                    .opacity(animateIn ? 1 : 0)
                    .offset(y: animateIn ? 0 : 20)
                    .animation(.easeOut(duration: 0.5).delay(0.25), value: animateIn)

                    Spacer().frame(height: 40)
                }
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(false)
        .onAppear {
            animateIn = true
            appVM.errorMessage = ""
        }
    }

    private func handleSignUp() {
        guard password == confirmPassword else {
            appVM.errorMessage = "Passwords don't match"
            return
        }
        appVM.addUser(name: name, loginId: loginId, password: password)
        
        // Signup success hone par dismiss karo
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            if appVM.errorMessage.isEmpty {
                dismiss()
            }
        }
    }
}

// MARK: - Reusable Field
struct CustomField: View {
    let icon: String
    let placeholder: String
    @Binding var text: String
    var isSecure: Bool = false

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 15))
                .foregroundColor(Color(hex: "43D9AD").opacity(0.8))
                .frame(width: 20)

            if isSecure {
                SecureField("", text: $text)
                    .font(.system(size: 15))
                    .foregroundColor(.white)
                    .placeholder(when: text.isEmpty) {
                        Text(placeholder)
                            .foregroundColor(Color.white.opacity(0.55))
                            .font(.system(size: 15))
                    }
            } else {
                TextField("", text: $text)
                    .font(.system(size: 15))
                    .foregroundColor(.white)
                    .placeholder(when: text.isEmpty) {
                        Text(placeholder)
                            .foregroundColor(Color.white.opacity(0.55))
                            .font(.system(size: 15))
                    }
            }
        }
        .padding(16)
        .background(Color.white.opacity(0.10))
        .cornerRadius(14)
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(Color.white.opacity(0.18), lineWidth: 1)
        )
    }
}

// MARK: - Placeholder Helper
extension View {
    func placeholder<Content: View>(
        when shouldShow: Bool,
        alignment: Alignment = .leading,
        @ViewBuilder placeholder: () -> Content
    ) -> some View {
        ZStack(alignment: alignment) {
            placeholder().opacity(shouldShow ? 1 : 0)
            self
        }
    }
}

#Preview {
    SignUpScreen()
        .environmentObject(AppViewModel())
}
