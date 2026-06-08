import Foundation
import SwiftUI
import MSAL

class AuthenticationManager: ObservableObject {
    @Published var isAuthenticated = false
    @Published var accessToken: String?
    @Published var errorMessage: String?
    
    // Configuration - These should be replaced with actual values from Azure AD
    private let clientId = "YOUR_CLIENT_ID"
    private let tenantId = "YOUR_TENANT_ID"
    private let authority = "https://login.microsoftonline.com/YOUR_TENANT_ID"
    private let redirectUri = "msauth.com.yourcompany.PhotoUpload://auth"
    
    private var application: MSALPublicClientApplication?
    private var accessTokenCache: MSALAccessTokenCache?
    
    init() {
        setupMSAL()
        checkExistingAuthentication()
    }
    
    private func setupMSAL() {
        do {
            let authorityURL = try URL(string: authority)
            application = try MSALPublicClientApplication(
                clientId: clientId,
                authority: authorityURL
            )
        } catch {
            print("Error setting up MSAL: \(error.localizedDescription)")
            errorMessage = "Failed to initialize authentication"
        }
    }
    
    private func checkExistingAuthentication() {
        // Check if we have a cached token
        if let cachedToken = UserDefaults.standard.string(forKey: "cachedAccessToken") {
            self.accessToken = cachedToken
            self.isAuthenticated = true
        }
    }
    
    func signIn() async {
        guard let application = application else {
            errorMessage = "Authentication not initialized"
            return
        }
        
        do {
            let scopes = ["https://graph.microsoft.com/.default"]
            
            let parameters = MSALInteractiveTokenParameters(
                scopes: scopes,
                webviewParameters: MSALWebviewParameters(
                    authPresentationViewController: nil
                )
            )
            
            let result = try await application.acquireToken(with: parameters)
            
            self.accessToken = result.accessToken
            self.isAuthenticated = true
            self.errorMessage = nil
            
            // Cache the token
            UserDefaults.standard.set(result.accessToken, forKey: "cachedAccessToken")
            
        } catch {
            print("Sign in error: \(error.localizedDescription)")
            errorMessage = "Sign in failed: \(error.localizedDescription)"
            isAuthenticated = false
        }
    }
    
    func signOut() {
        accessToken = nil
        isAuthenticated = false
        UserDefaults.standard.removeObject(forKey: "cachedAccessToken")
        
        // Clear MSAL cache
        guard let application = application else { return }
        
        do {
            try application.removeAllAccounts { error in
                if let error = error {
                    print("Error removing accounts: \(error.localizedDescription)")
                }
            }
        } catch {
            print("Error signing out: \(error.localizedDescription)")
        }
    }
    
    func getAccessTokenSilently() async -> String? {
        guard let application = application else { return nil }
        
        do {
            let scopes = ["https://graph.microsoft.com/.default"]
            
            // Try to get accounts
            let accounts = try application.allAccounts()
            guard let account = accounts.first else {
                return nil
            }
            
            let parameters = MSALSilentTokenParameters(
                scopes: scopes,
                account: account
            )
            
            let result = try await application.acquireTokenSilent(with: parameters)
            
            self.accessToken = result.accessToken
            UserDefaults.standard.set(result.accessToken, forKey: "cachedAccessToken")
            
            return result.accessToken
        } catch {
            print("Silent token acquisition failed: \(error.localizedDescription)")
            return nil
        }
    }
}
