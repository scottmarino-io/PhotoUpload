import Foundation
import Photos
import SwiftUI

class UploadManager: ObservableObject {
    @Published var totalUploaded: Int = 0
    @Published var pendingCount: Int = 0
    @Published var failedCount: Int = 0
    @Published var isUploading: Bool = false
    
    private let photoLibrary = PHPhotoLibrary.shared()
    private var uploadHistory: Set<String> = []
    private let userDefaults = UserDefaults.standard
    
    private var authenticationManager: AuthenticationManager?
    private var settingsManager: SettingsManager?
    
    init() {
        loadUploadHistory()
        setupPhotoLibraryObserver()
    }
    
    func configure(authenticationManager: AuthenticationManager, settingsManager: SettingsManager) {
        self.authenticationManager = authenticationManager
        self.settingsManager = settingsManager
    }
    
    private func loadUploadHistory() {
        if let history = userDefaults.array(forKey: "uploadHistory") as? [String] {
            uploadHistory = Set(history)
            totalUploaded = uploadHistory.count
        }
    }
    
    private func saveUploadHistory() {
        userDefaults.set(Array(uploadHistory), forKey: "uploadHistory")
    }
    
    private func setupPhotoLibraryObserver() {
        PHPhotoLibrary.shared().register(self)
    }
    
    func startManualUpload() async {
        await uploadAllPhotos()
    }
    
    private func uploadAllPhotos() async {
        isUploading = true
        
        let fetchOptions = PHFetchOptions()
        fetchOptions.sortDescriptors = [NSSortDescriptor(key: "creationDate", ascending: true)]
        
        let assets = PHAsset.fetchAssets(with: .image, options: fetchOptions)
        
        pendingCount = assets.count - uploadHistory.count
        
        for i in 0..<assets.count {
            let asset = assets.object(at: i)
            await uploadPhoto(asset)
        }
        
        isUploading = false
    }
    
    private func uploadPhoto(_ asset: PHAsset) async {
        let assetIdentifier = asset.localIdentifier
        
        // Skip if already uploaded
        if uploadHistory.contains(assetIdentifier) {
            return
        }
        
        // Get photo data
        guard let imageData = await getPhotoData(from: asset) else {
            failedCount += 1
            return
        }
        
        // Generate hash for duplicate detection
        let hash = generateHash(from: imageData)
        
        // Upload to SharePoint
        let success = await uploadToSharePoint(imageData: imageData, asset: asset, hash: hash)
        
        if success {
            uploadHistory.insert(assetIdentifier)
            totalUploaded += 1
            pendingCount = max(0, pendingCount - 1)
            saveUploadHistory()
        } else {
            failedCount += 1
        }
    }
    
    private func getPhotoData(from asset: PHAsset) async -> Data? {
        let options = PHImageRequestOptions()
        options.isSynchronous = true
        options.deliveryMode = .highQualityFormat
        options.isNetworkAccessAllowed = true
        
        return await withCheckedContinuation { continuation in
            let targetSize = CGSize(width: asset.pixelWidth, height: asset.pixelHeight)
            
            PHImageManager.default().requestImageData(for: asset, options: options) { data, _, _, info in
                continuation.resume(returning: data)
            }
        }
    }
    
    private func generateHash(from data: Data) -> String {
        return data.sha256()
    }
    
    private func uploadToSharePoint(imageData: Data, asset: PHAsset, hash: String) async -> Bool {
        guard let accessToken = authenticationManager?.accessToken,
              let siteURL = settingsManager?.sharePointSiteURL,
              let libraryName = settingsManager?.documentLibraryName,
              !siteURL.isEmpty else {
            print("Missing authentication or configuration")
            return false
        }
        
        let client = SharePointClient(
            baseURL: siteURL,
            accessToken: accessToken,
            documentLibrary: libraryName
        )
        
        // Generate filename from asset
        let fileName = generateFileName(from: asset)
        
        // Get creation date
        let creationDate = asset.creationDate ?? Date()
        
        do {
            return try await client.uploadPhoto(
                imageData: imageData,
                fileName: fileName,
                creationDate: creationDate
            )
        } catch {
            print("Upload failed: \(error.localizedDescription)")
            return false
        }
    }
    
    private func generateFileName(from asset: PHAsset) -> String {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyyMMdd_HHmmss"
        let dateString = dateFormatter.string(from: asset.creationDate ?? Date())
        
        // Use asset identifier as unique suffix
        let identifier = asset.localIdentifier.replacingOccurrences(of: "/", with: "_")
        let shortIdentifier = String(identifier.prefix(8))
        
        return "IMG_\(dateString)_\(shortIdentifier).jpg"
    }
    
    func clearHistory() {
        uploadHistory.removeAll()
        totalUploaded = 0
        pendingCount = 0
        failedCount = 0
        saveUploadHistory()
    }
}

extension UploadManager: PHPhotoLibraryChangeObserver {
    func photoLibraryDidChange(_ changeInstance: PHChange) {
        DispatchQueue.main.async {
            Task {
                await self.handlePhotoLibraryChanges(changeInstance)
            }
        }
    }
    
    private func handlePhotoLibraryChanges(_ changeInstance: PHChange) async {
        // Check for new photos and upload them
        let fetchOptions = PHFetchOptions()
        let assets = PHAsset.fetchAssets(with: .image, options: fetchOptions)
        
        for i in 0..<assets.count {
            let asset = assets.object(at: i)
            
            if let changes = changeInstance.changeDetails(for: asset),
               changes.insertedObjects.count > 0 {
                await uploadPhoto(asset)
            }
        }
    }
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
