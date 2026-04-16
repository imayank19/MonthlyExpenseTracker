//
//  KeychainHelper.swift
//  MonthyExpenseTracker
//
//  Created by Mayank Malik on 17/04/26.
//


import Foundation
import Security

class KeychainHelper {
    
    static let shared = KeychainHelper()
    private init() {}
    
    // MARK: - Save password to Keychain
    func save(password: String, for account: String) -> Bool {
        guard let data = password.data(using: .utf8) else { return false }
        
        // Delete old one first
        delete(for: account)
        
        let query: [String: Any] = [
            kSecClass as String:       kSecClassGenericPassword,
            kSecAttrAccount as String: account,
            kSecAttrService as String: "com.yourapp.expensetracker",
            kSecValueData as String:   data
        ]
        
        let status = SecItemAdd(query as CFDictionary, nil)
        return status == errSecSuccess
    }
    
    // MARK: - Retrieve password from Keychain
    func getPassword(for account: String) -> String? {
        let query: [String: Any] = [
            kSecClass as String:       kSecClassGenericPassword,
            kSecAttrAccount as String: account,
            kSecAttrService as String: "com.yourapp.expensetracker",
            kSecReturnData as String:  true,
            kSecMatchLimit as String:  kSecMatchLimitOne
        ]
        
        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        
        guard status == errSecSuccess,
              let data = result as? Data,
              let password = String(data: data, encoding: .utf8)
        else { return nil }
        
        return password
    }
    
    // MARK: - Delete password from Keychain
    func delete(for account: String) {
        let query: [String: Any] = [
            kSecClass as String:       kSecClassGenericPassword,
            kSecAttrAccount as String: account,
            kSecAttrService as String: "com.yourapp.expensetracker"
        ]
        SecItemDelete(query as CFDictionary)
    }
}