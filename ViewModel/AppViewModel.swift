import Combine
import Foundation
import FirebaseAuth
import FirebaseFirestore

final class AppViewModel: ObservableObject {

    @Published var users: [User] = []
    @Published var loginUser: User?
    @Published var selectedUser: User?
    @Published var isLoading = false
    @Published var errorMessage = ""

    private let key = "users_v1"
    private let db = Firestore.firestore()

    init() {
        load()
        
        
        print("👥 Saved Users:")
        for user in users {
            print("  Name: \(user.name) | LoginID: \(user.loginId)")
        }
        
       
    }
    func deleteLocalUser(user: User) {
        users.removeAll { $0.id == user.id }
        saveUsersIfNeeded()
    }
    
    // MARK: - Signup — Firebase Auth + Firestore
    func addUser(name: String, loginId: String, password: String) {
        isLoading = true
        errorMessage = ""

        // loginId = email hai Firebase ke liye
        Auth.auth().createUser(withEmail: loginId, password: password) { [weak self] result, error in
            guard let self = self else { return }
            self.isLoading = false

            if let error = error {
                self.errorMessage = error.localizedDescription
                return
            }

            guard let uid = result?.user.uid else { return }

            // Firebase Auth success — ab Firestore mein user save karo
            let userData: [String: Any] = [
                "uid": uid,
                "name": name,
                "loginId": loginId,
                "createdAt": Timestamp()
            ]

            self.db.collection("users").document(uid).setData(userData) { error in
                if let error = error {
                    self.errorMessage = error.localizedDescription
                    return
                }

                // Local mein bhi save karo
                let newUser = User(name: name, loginId: loginId, password: "")
                DispatchQueue.main.async {
                    self.users.append(newUser)
                    self.save()
                }
            }
        }
    }

    // MARK: - Login — Firebase Auth
    func firebaseLogin(loginId: String, password: String, completion: @escaping (Bool) -> Void) {
        isLoading = true
        errorMessage = ""

        Auth.auth().signIn(withEmail: loginId, password: password) { [weak self] result, error in
            guard let self = self else { return }
            self.isLoading = false

            if error != nil {
                self.errorMessage = "Wrong email or password"
                completion(false)
                return
            }

            // Login success — selectedUser set karo
            if let user = self.users.first(where: { $0.loginId == loginId }) {
                DispatchQueue.main.async {
                    self.selectedUser = user
                    self.loginUser = nil
                }
            }
            completion(true)
        }
    }

    // MARK: - Purana login (abhi bhi kaam karega)
    func login(password: String) -> Bool {
        guard let user = loginUser else { return false }
        if user.password == password {
            selectedUser = user
            loginUser = nil
            return true
        }
        return false
    }

    // MARK: - Select User
    func selectUser(_ user: User) {
        loginUser = user
    }

    // MARK: - Logout
    func logout() {
        try? Auth.auth().signOut()
        selectedUser = nil
    }

    // MARK: - Save locally
    private func save() {
        if let data = try? JSONEncoder().encode(users) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }

    func saveUsersIfNeeded() {
        save()
    }
    
    // MARK: - Firestore mein transaction save karo
    func saveTransactionToFirestore(_ transaction: Transaction) {
        guard let uid = Auth.auth().currentUser?.uid else { return }

        let data: [String: Any] = [
            "id":     transaction.id.uuidString,
            "title":  transaction.title,
            "amount": transaction.amount,
            "type":   transaction.type == .income ? "income" : "expense",
            "date":   Timestamp(date: transaction.date)
        ]

        db.collection("users")
            .document(uid)
            .collection("transactions")
            .document(transaction.id.uuidString)
            .setData(data) { error in
                if let error = error {
                    print("❌ Transaction save failed: \(error.localizedDescription)")
                } else {
                    print("✅ Transaction saved to Firestore")
                }
            }
    }

    // MARK: - Firestore se transaction delete karo
    func deleteTransactionFromFirestore(id: UUID) {
        guard let uid = Auth.auth().currentUser?.uid else { return }

        db.collection("users")
            .document(uid)
            .collection("transactions")
            .document(id.uuidString)
            .delete { error in
                if let error = error {
                    print("❌ Delete failed: \(error.localizedDescription)")
                } else {
                    print("✅ Transaction deleted from Firestore")
                }
            }
    }

    // MARK: - Naam update karo
    func updateUserName(newName: String, completion: @escaping (Bool) -> Void) {
        guard let uid = Auth.auth().currentUser?.uid,
              let userIndex = users.firstIndex(where: { $0.id == selectedUser?.id })
        else { return }

        db.collection("users").document(uid).updateData(["name": newName]) { error in
            if let error = error {
                DispatchQueue.main.async {
                    self.errorMessage = error.localizedDescription
                    completion(false)
                }
                return
            }
            DispatchQueue.main.async {
                self.users[userIndex].name = newName
                self.selectedUser = self.users[userIndex]
                self.saveUsersIfNeeded()
                completion(true)
            }
        }
    }

    // MARK: - Email update karo
    func updateEmail(newEmail: String, password: String, completion: @escaping (Bool) -> Void) {
        guard let user = Auth.auth().currentUser,
              let userIndex = users.firstIndex(where: { $0.id == selectedUser?.id })
        else { return }

        // Re-authenticate pehle
        let credential = EmailAuthProvider.credential(
            withEmail: user.email ?? "",
            password: password
        )

        user.reauthenticate(with: credential) { _, error in
            if error != nil {
                DispatchQueue.main.async {
                    self.errorMessage = "Wrong password"
                    completion(false)
                }
                return
            }

            user.sendEmailVerification(beforeUpdatingEmail: newEmail) { error in
                if let error = error {
                    DispatchQueue.main.async {
                        self.errorMessage = error.localizedDescription
                        completion(false)
                    }
                    return
                }

                // Firestore mein bhi update karo
                self.db.collection("users").document(user.uid)
                    .updateData(["loginId": newEmail]) { _ in }

                DispatchQueue.main.async {
                    self.users[userIndex].loginId = newEmail
                    self.selectedUser = self.users[userIndex]
                    self.saveUsersIfNeeded()
                    completion(true)
                }
            }
        }
    }

    // MARK: - Password update karo
    func updatePassword(currentPassword: String, newPassword: String, completion: @escaping (Bool) -> Void) {
        guard let user = Auth.auth().currentUser else { return }

        let credential = EmailAuthProvider.credential(
            withEmail: user.email ?? "",
            password: currentPassword
        )

        user.reauthenticate(with: credential) { _, error in
            if error != nil {
                DispatchQueue.main.async {
                    self.errorMessage = "Current password is wrong"
                    completion(false)
                }
                return
            }

            user.updatePassword(to: newPassword) { error in
                if let error = error {
                    DispatchQueue.main.async {
                        self.errorMessage = error.localizedDescription
                        completion(false)
                    }
                    return
                }
                DispatchQueue.main.async {
                    completion(true)
                }
            }
        }
    }

    // MARK: - User delete karo
    func deleteUser(password: String, completion: @escaping (Bool) -> Void) {
        // Pehle us user ko Firebase mein sign in karo
        guard let userToDelete = selectedUser ?? users.first else {
            completion(false)
            return
        }

        Auth.auth().signIn(withEmail: userToDelete.loginId, password: password) { [weak self] result, error in
            guard let self = self else { return }

            if let error = error {
                DispatchQueue.main.async {
                    self.errorMessage = "Wrong password"
                    completion(false)
                }
                return
            }

            guard let firebaseUser = result?.user else {
                completion(false)
                return
            }

            // Firestore se transactions delete karo
            let txRef = self.db.collection("users").document(firebaseUser.uid).collection("transactions")
            txRef.getDocuments { snapshot, _ in
                snapshot?.documents.forEach { $0.reference.delete() }
            }

            // Firestore se user delete karo
            self.db.collection("users").document(firebaseUser.uid).delete()

            // Firebase Auth se delete karo
            firebaseUser.delete { error in
                if let error = error {
                    DispatchQueue.main.async {
                        self.errorMessage = error.localizedDescription
                        completion(false)
                    }
                    return
                }

                DispatchQueue.main.async {
                    self.selectedUser = nil
                    completion(true)
                    print("✅ User deleted from Firebase")
                }
            }
        }
    }
    
    // MARK: - Firestore se saare transactions load karo
    func loadTransactionsFromFirestore() {
        guard let uid = Auth.auth().currentUser?.uid,
              let userIndex = users.firstIndex(where: { $0.id == selectedUser?.id })
        else { return }

        db.collection("users")
            .document(uid)
            .collection("transactions")
            .getDocuments { [weak self] snapshot, error in
                guard let self = self else { return }
                if let error = error {
                    print("❌ Load failed: \(error.localizedDescription)")
                    return
                }

                let transactions: [Transaction] = snapshot?.documents.compactMap { doc in
                    let d = doc.data()
                    guard
                        let idStr  = d["id"]     as? String,
                        let id     = UUID(uuidString: idStr),
                        let title  = d["title"]  as? String,
                        let amount = d["amount"] as? Double,
                        let type   = d["type"]   as? String,
                        let ts     = d["date"]   as? Timestamp
                    else { return nil }

                    return Transaction(
                        id:     id,
                        title:  title,
                        amount: amount,
                        date:   ts.dateValue(),
                        type:   type == "income" ? .income : .expense
                    )
                } ?? []

                DispatchQueue.main.async {
                    self.users[userIndex].transactions = transactions
                    self.selectedUser = self.users[userIndex]
                    self.saveUsersIfNeeded()
                    print("✅ \(transactions.count) transactions loaded")
                }
            }
    }

    // MARK: - Load locally
    private func load() {
        if let data = UserDefaults.standard.data(forKey: key),
           let decoded = try? JSONDecoder().decode([User].self, from: data) {
            users = decoded
        }
    }
}
