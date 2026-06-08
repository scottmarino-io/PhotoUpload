import SwiftUI

struct ContentView: View {
    @EnvironmentObject var authenticationManager: AuthenticationManager
    @EnvironmentObject var settingsManager: SettingsManager
    @EnvironmentObject var uploadManager: UploadManager
    
    var body: some View {
        if authenticationManager.isAuthenticated {
            SettingsView()
        } else {
            LoginView()
        }
    }
}
