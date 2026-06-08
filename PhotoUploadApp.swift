import SwiftUI

@main
struct PhotoUploadApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    
    @StateObject private var authenticationManager = AuthenticationManager()
    @StateObject private var settingsManager = SettingsManager()
    @StateObject private var uploadManager = UploadManager()
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(authenticationManager)
                .environmentObject(settingsManager)
                .environmentObject(uploadManager)
                .onAppear {
                    uploadManager.configure(
                        authenticationManager: authenticationManager,
                        settingsManager: settingsManager
                    )
                    BackgroundUploadManager.shared.configure(uploadManager: uploadManager)
                }
        }
    }
}
