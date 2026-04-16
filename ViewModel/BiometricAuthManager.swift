//
//  BiometricAuthManager.swift
//  MonthyExpenseTracker
//
//  Created by Mayank Malik on 17/04/26.
//


import LocalAuthentication
import Foundation

class BiometricAuthManager: ObservableObject {
    
    @Published var isBiometricAvailable = false
    @Published var biometricType: LABiometryType = .none
    
    // UserDefaults key to track if user enabled biometric login
    private let biometricEnabledKey = "biometric_enabled"
    private let biometricUserKey = "biometric_user_loginId"
    
    init() {
        checkBiometricAvailability()
    }
    
    // MARK: - Check if device supports Face ID / Touch ID
    func checkBiometricAvailability() {
        let context = LAContext()
        var error: NSError?
        
        if context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) {
            isBiometricAvailable = true
            biometricType = context.biometryType
        } else {
            isBiometricAvailable = false
            biometricType = .none
        }
    }
    
    // MARK: - Biometric type label
    var biometricLabel: String {
        switch biometricType {
        case .faceID:  return "Face ID"
        case .touchID: return "Touch ID"
        default:       return "Biometric"
        }
    }
    
    // MARK: - Biometric icon
    var biometricIcon: String {
        switch biometricType {
        case .faceID:  return "faceid"
        case .touchID: return "touchid"
        default:       return "lock.shield"
        }
    }
    
    // MARK: - Is biometric login enabled by user?
    var isBiometricEnabled: Bool {
        get { UserDefaults.standard.bool(forKey: biometricEnabledKey) }
        set { UserDefaults.standard.set(newValue, forKey: biometricEnabledKey) }
    }
    
    // MARK: - Save which user enabled biometric
    var savedBiometricLoginId: String? {
        get { UserDefaults.standard.string(forKey: biometricUserKey) }
        set { UserDefaults.standard.set(newValue, forKey: biometricUserKey) }
    }
    
    // MARK: - Enable biometric for a user
    func enableBiometric(for loginId: String) {
        isBiometricEnabled = true
        savedBiometricLoginId = loginId
    }
    
    // MARK: - Disable biometric
    func disableBiometric() {
        isBiometricEnabled = false
        savedBiometricLoginId = nil
    }
    
    // MARK: - Authenticate with Face ID / Touch ID
    func authenticate(completion: @escaping (Bool, String?) -> Void) {
        let context = LAContext()
        var error: NSError?
        
        guard context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) else {
            completion(false, error?.localizedDescription ?? "Biometric not available")
            return
        }
        
        let reason = "Sign in to your account"
        
        context.evaluatePolicy(
            .deviceOwnerAuthenticationWithBiometrics,
            localizedReason: reason
        ) { success, authError in
            DispatchQueue.main.async {
                if success {
                    completion(true, nil)
                } else {
                    completion(false, authError?.localizedDescription ?? "Authentication failed")
                }
            }
        }
    }
}