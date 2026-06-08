import Foundation
import BackgroundTasks

class BackgroundUploadManager {
    static let shared = BackgroundUploadManager()
    
    private let backgroundTaskIdentifier = "com.yourcompany.PhotoUpload.backgroundUpload"
    private var uploadManager: UploadManager?
    
    private init() {
        registerBackgroundTask()
    }
    
    func configure(uploadManager: UploadManager) {
        self.uploadManager = uploadManager
    }
    
    private func registerBackgroundTask() {
        BGTaskScheduler.shared.register(forTaskWithIdentifier: backgroundTaskIdentifier) { task in
            self.handleBackgroundTask(task as! BGProcessingTask)
        }
    }
    
    private func handleBackgroundTask(_ task: BGProcessingTask) {
        // Schedule the next background task
        scheduleBackgroundUpload()
        
        // Perform upload
        Task {
            await performBackgroundUpload()
            task.setTaskCompleted(success: true)
        }
    }
    
    func scheduleBackgroundUpload() {
        let request = BGProcessingTaskRequest(identifier: backgroundTaskIdentifier)
        request.requiresNetworkConnectivity = true
        request.requiresExternalPower = false
        
        do {
            try BGTaskScheduler.shared.submit(request)
        } catch {
            print("Could not schedule background task: \(error)")
        }
    }
    
    private func performBackgroundUpload() async {
        // Integrate with UploadManager to perform uploads in the background
        await uploadManager?.startManualUpload()
    }
}
