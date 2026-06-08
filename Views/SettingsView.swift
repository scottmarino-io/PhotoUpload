import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var authenticationManager: AuthenticationManager
    @EnvironmentObject var settingsManager: SettingsManager
    @EnvironmentObject var uploadManager: UploadManager
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("SharePoint Configuration")) {
                    TextField("Site URL", text: $settingsManager.sharePointSiteURL)
                        .textInputAutocapitalization(.never)
                        .disableAutocorrection(true)
                    
                    TextField("Document Library", text: $settingsManager.documentLibraryName)
                }
                
                Section(header: Text("Authentication")) {
                    HStack {
                        Text("Status")
                        Spacer()
                        Text(authenticationManager.isAuthenticated ? "Signed In" : "Not Signed In")
                            .foregroundColor(authenticationManager.isAuthenticated ? .green : .red)
                    }
                    
                    Button(action: {
                        authenticationManager.signOut()
                    }) {
                        Text("Sign Out")
                            .foregroundColor(.red)
                    }
                }
                
                Section(header: Text("Upload Status")) {
                    HStack {
                        Text("Total Uploaded")
                        Spacer()
                        Text("\(uploadManager.totalUploaded)")
                    }
                    
                    HStack {
                        Text("Pending")
                        Spacer()
                        Text("\(uploadManager.pendingCount)")
                    }
                    
                    HStack {
                        Text("Failed")
                        Spacer()
                        Text("\(uploadManager.failedCount)")
                    }
                }
                
                Section {
                    Button(action: {
                        Task {
                            await uploadManager.startManualUpload()
                        }
                    }) {
                        HStack {
                            Image(systemName: "arrow.up.circle.fill")
                            Text("Upload Now")
                        }
                        .foregroundColor(.blue)
                    }
                    
                    Button(action: {
                        uploadManager.clearHistory()
                    }) {
                        HStack {
                            Image(systemName: "trash")
                            Text("Clear Upload History")
                        }
                        .foregroundColor(.red)
                    }
                }
            }
            .navigationTitle("Settings")
        }
    }
}
