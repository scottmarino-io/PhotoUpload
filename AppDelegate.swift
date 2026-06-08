import UIKit
import BackgroundTasks
import MSAL
import Photos

class AppDelegate: NSObject, UIApplicationDelegate {
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey : Any]? = nil) -> Bool {
        // Register background tasks
        BackgroundUploadManager.shared.scheduleBackgroundUpload()
        
        // Request photo library permission
        PHPhotoLibrary.requestAuthorization { status in
            if status == .authorized {
                print("Photo library access granted")
            } else {
                print("Photo library access denied")
            }
        }
        
        return true
    }
    
    func application(_ app: UIApplication, open url: URL, options: [UIApplication.OpenURLOptionsKey : Any] = [:]) -> Bool {
        // Handle MSAL callback
        MSALPublicClientApplication.handleMSALResponse(url, sourceApplication: options[.sourceApplication] as? String)
        
        return true
    }
    
    func applicationDidEnterBackground(_ application: UIApplication) {
        // Schedule background upload when app enters background
        BackgroundUploadManager.shared.scheduleBackgroundUpload()
    }
    
    func applicationWillTerminate(_ application: UIApplication) {
        // Clean up if needed
    }
}
