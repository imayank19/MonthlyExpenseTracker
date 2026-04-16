import SwiftUI

struct LoginView: View {

    @EnvironmentObject var appVM: AppViewModel
    @State private var password = ""
    @State private var isShaking = false
    @State private var animateIn = false

    var user: User? { appVM.loginUser }

    var avatarColor: Color {
        guard let name = user?.name else { return Color(hex: "6C63FF") }
        let colors: [Color] = [
            Color(hex: "6C63FF"), Color(hex: "FF6584"),
            Color(hex: "43D9AD"), Color(hex: "F7B731"),
            Color(hex: "FF5E57")
        ]
        return colors[abs(name.hashValue) % colors.count]
    }

    var initials: String {
        guard let name = user?.name else { return "?" }
        let parts = name.split(separator: " ")
        if parts.count >= 2 {
            return String(parts[0].prefix(1) + parts[1].prefix(1)).uppercased()
        }
        return String(name.prefix(2)).uppercased()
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
                .fill(avatarColor.opacity(0.12))
                .frame(width: 300, height: 300)
                .blur(radius: 80)
                .offset(x: -80, y: 150)

            VStack(spacing: 0) {
                Spacer()

                // Avatar
                ZStack {
                    Circle()
                        .fill(avatarColor.opacity(0.15))
                        .frame(width: 100, height: 100)
                    Circle()
                        .stroke(avatarColor.opacity(0.5), lineWidth: 2)
                        .frame(width: 100, height: 100)
                    Text(initials)
                        .font(.system(size: 36, weight: .bold, design: .rounded))
                        .foregroundColor(avatarColor)
                }
                .scaleEffect(animateIn ? 1 : 0.7)
                .opacity(animateIn ? 1 : 0)
                .animation(.spring(response: 0.5, dampingFraction: 0.7).delay(0.1), value: animateIn)

                Spacer().frame(height: 20)

                Text("Welcome back,")
                    .font(.system(size: 16))
                    .foregroundColor(Color.white.opacity(0.45))
                    .opacity(animateIn ? 1 : 0)
                    .animation(.easeOut.delay(0.2), value: animateIn)

                Text(user?.name ?? "")
                    .font(.system(size: 26, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                    .opacity(animateIn ? 1 : 0)
                    .animation(.easeOut.delay(0.25), value: animateIn)

                Spacer().frame(height: 48)

                VStack(spacing: 16) {

                    // Password field
                    ZStack(alignment: .leading) {
                        if password.isEmpty {
                            HStack(spacing: 10) {
                                Image(systemName: "lock.fill")
                                    .font(.system(size: 14))
                                    .foregroundColor(Color(hex: "6C63FF").opacity(0.8))
                                Text("Enter password")
                                    .font(.system(size: 16))
                                    .foregroundColor(Color.white.opacity(0.55))
                            }
                            .padding(.leading, 16)
                        }
                        SecureField("", text: $password)
                            .font(.system(size: 16))
                            .foregroundColor(.white)
                            .padding(16)
                    }
                    .frame(maxWidth: .infinity, minHeight: 52)
                    .background(Color.white.opacity(0.10))
                    .cornerRadius(14)
                    .overlay(
                        RoundedRectangle(cornerRadius: 14)
                            .stroke(
                                appVM.errorMessage.isEmpty
                                    ? Color.white.opacity(0.18)
                                    : Color(hex: "FF6584").opacity(0.6),
                                lineWidth: 1
                            )
                    )
                    .offset(x: isShaking ? -8 : 0)

                    // Error message
                    if !appVM.errorMessage.isEmpty {
                        HStack {
                            Image(systemName: "exclamationmark.circle.fill")
                                .foregroundColor(Color(hex: "FF6584"))
                            Text(appVM.errorMessage)
                                .font(.system(size: 13))
                                .foregroundColor(Color(hex: "FF6584"))
                            Spacer()
                        }
                    }

                    // Login button
                    Button {
                        handleLogin()
                    } label: {
                        ZStack {
                            Text("Sign In")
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
                                colors: [Color(hex: "6C63FF"), Color(hex: "A78BFA")],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .cornerRadius(14)
                        .shadow(color: Color(hex: "6C63FF").opacity(0.4), radius: 12, y: 6)
                    }
                    .disabled(password.isEmpty || appVM.isLoading)
                    .opacity(password.isEmpty ? 0.5 : 1)
                }
                .padding(.horizontal, 32)
                .opacity(animateIn ? 1 : 0)
                .offset(y: animateIn ? 0 : 20)
                .animation(.easeOut(duration: 0.5).delay(0.3), value: animateIn)

                Spacer().frame(height: 32)

                // Back button
                Button {
                    appVM.loginUser = nil
                    appVM.errorMessage = ""
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "arrow.left")
                        Text("Switch Profile")
                    }
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(Color.white.opacity(0.35))
                }
                .opacity(animateIn ? 1 : 0)
                .animation(.easeOut.delay(0.4), value: animateIn)

                Spacer()
            }
        }
        .navigationBarHidden(true)
        .onAppear {
            animateIn = true
            appVM.errorMessage = ""
        }
    }

    private func handleLogin() {
        guard let loginId = user?.loginId else { return }

        appVM.firebaseLogin(loginId: loginId, password: password) { success in
            if !success {
                withAnimation(.default) { isShaking = true }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                    withAnimation(.default) { isShaking = false }
                }
            }
        }
    }
}

#Preview {
    LoginView()
        .environmentObject(AppViewModel())
}
