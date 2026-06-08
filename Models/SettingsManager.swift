import Foundation
import SwiftUI

class SettingsManager: ObservableObject {
    @Published var sharePointSiteURL: String {
        didSet {
            UserDefaults.standard.set(sharePointSiteURL, forKey: "sharePointSiteURL")
        }
    }
    
    @Published var documentLibraryName: String {
        didSet {
            UserDefaults.standard.set(documentLibraryName, forKey: "documentLibraryName")
        }
    }
    
    init() {
        self.sharePointSiteURL = UserDefaults.standard.string(forKey: "sharePointSiteURL") ?? ""
        self.documentLibraryName = UserDefaults.standard.string(forKey: "documentLibraryName") ?? "Documents"
    }
}
