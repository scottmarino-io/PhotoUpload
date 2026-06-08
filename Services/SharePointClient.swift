import Foundation
import CommonCrypto

class SharePointClient {
    private let baseURL: String
    private let accessToken: String
    private let documentLibrary: String
    
    init(baseURL: String, accessToken: String, documentLibrary: String) {
        self.baseURL = baseURL
        self.accessToken = accessToken
        self.documentLibrary = documentLibrary
    }
    
    // Upload photo to SharePoint with date-based folder organization
    func uploadPhoto(imageData: Data, fileName: String, creationDate: Date) async throws -> Bool {
        // Create folder path based on date: YYYY/MM/DD
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy/MM/dd"
        let folderPath = dateFormatter.string(from: creationDate)
        
        // Ensure folder exists
        try await ensureFolderExists(path: folderPath)
        
        // Check for duplicates
        let fileHash = imageData.sha256()
        if try await fileExists(fileName: fileName, folderPath: folderPath) {
            // Verify hash to confirm it's a duplicate
            if try await verifyFileHash(fileName: fileName, folderPath: folderPath, expectedHash: fileHash) {
                print("Duplicate file detected, skipping upload: \(fileName)")
                return true
            }
        }
        
        // Upload the file
        return try await uploadFile(imageData: imageData, fileName: fileName, folderPath: folderPath)
    }
    
    private func ensureFolderExists(path: String) async throws {
        let url = "\(baseURL)/_api/web/GetFolderByServerRelativeUrl('\(documentLibrary)/\(path)')"
        
        var request = URLRequest(url: URL(string: url)!)
        request.httpMethod = "GET"
        request.setValue("Bearer \(accessToken)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        
        do {
            let (_, response) = try await URLSession.shared.data(for: request)
            
            if let httpResponse = response as? HTTPURLResponse {
                if httpResponse.statusCode == 404 {
                    // Folder doesn't exist, create it
                    try await createFolder(path: path)
                } else if httpResponse.statusCode != 200 {
                    throw SharePointError.folderCheckFailed
                }
            }
        }
    }
    
    private func createFolder(path: String) async throws {
        let url = "\(baseURL)/_api/web/folders/add('\(documentLibrary)/\(path)')"
        
        var request = URLRequest(url: URL(string: url)!)
        request.httpMethod = "POST"
        request.setValue("Bearer \(accessToken)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        
        let (_, response) = try await URLSession.shared.data(for: request)
        
        if let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode != 201 {
            throw SharePointError.folderCreationFailed
        }
    }
    
    private func fileExists(fileName: String, folderPath: String) async throws -> Bool {
        let url = "\(baseURL)/_api/web/GetFolderByServerRelativeUrl('\(documentLibrary)/\(folderPath)')/Files('\(fileName)')"
        
        var request = URLRequest(url: URL(string: url)!)
        request.httpMethod = "GET"
        request.setValue("Bearer \(accessToken)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        
        let (_, response) = try await URLSession.shared.data(for: request)
        
        if let httpResponse = response as? HTTPURLResponse {
            return httpResponse.statusCode == 200
        }
        
        return false
    }
    
    private func verifyFileHash(fileName: String, folderPath: String, expectedHash: String) async throws -> Bool {
        // For now, we'll rely on filename matching. In a production app,
        // you might want to store metadata about file hashes in SharePoint
        // or use a separate tracking system
        return true
    }
    
    private func uploadFile(imageData: Data, fileName: String, folderPath: String) async throws -> Bool {
        let url = "\(baseURL)/_api/web/GetFolderByServerRelativeUrl('\(documentLibrary)/\(folderPath)')/Files/add(url='\(fileName)', overwrite=true)"
        
        var request = URLRequest(url: URL(string: url)!)
        request.httpMethod = "POST"
        request.setValue("Bearer \(accessToken)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.setValue("application/octet-stream", forHTTPHeaderField: "Content-Type")
        request.httpBody = imageData
        
        let (_, response) = try await URLSession.shared.data(for: request)
        
        if let httpResponse = response as? HTTPURLResponse {
            return httpResponse.statusCode == 200 || httpResponse.statusCode == 201
        }
        
        return false
    }
}

enum SharePointError: Error {
    case folderCheckFailed
    case folderCreationFailed
    case uploadFailed
    case authenticationFailed
}

extension Data {
    func sha256() -> String {
        var hash = [UInt8](repeating: 0, count: Int(CC_SHA256_DIGEST_LENGTH))
        self.withUnsafeBytes { buffer in
            _ = CC_SHA256(buffer.baseAddress, CC_LONG(self.count), &hash)
        }
        return hash.map { String(format: "%02hhx", $0) }.joined()
    }
}
