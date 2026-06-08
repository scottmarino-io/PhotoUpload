# Xcode Project Setup Instructions

This guide will help you set up the PhotoUpload iOS project in Xcode.

## Step 1: Create New Xcode Project

1. Open Xcode
2. Select **File > New > Project**
3. Choose **iOS > App**
4. Click **Next**
5. Configure the project:
   - **Product Name**: PhotoUpload
   - **Team**: Select your development team
   - **Organization Identifier**: com.yourcompany (replace with your organization)
   - **Bundle Identifier**: com.yourcompany.PhotoUpload
   - **Interface**: SwiftUI
   - **Language**: Swift
   - **Storage**: None
   - **Include Tests**: Unchecked (optional)
6. Click **Next** and choose the save location (the current directory)

## Step 2: Add Existing Files to Project

1. In Xcode, delete the default `ContentView.swift` and `PhotoUploadApp.swift` files (move to trash)
2. Right-click on the project folder in the navigator
3. Select **Add Files to "PhotoUpload"**
4. Navigate to the project directory and select all the Swift files:
   - `PhotoUploadApp.swift`
   - `ContentView.swift`
   - `AppDelegate.swift`
   - `Models/AuthenticationManager.swift`
   - `Models/SettingsManager.swift`
   - `Views/LoginView.swift`
   - `Views/SettingsView.swift`
   - `Services/UploadManager.swift`
   - `Services/SharePointClient.swift`
   - `Services/BackgroundUploadManager.swift`
5. Ensure **"Copy items if needed"** is unchecked
6. Ensure **"Create groups"** is selected
7. Click **Add**

## Step 3: Configure Info.plist

1. Delete the default `Info.plist` file in Xcode
2. Add the provided `Info.plist` file using the same process as Step 2
3. Or manually add these keys to your existing Info.plist:

```xml
<key>NSPhotoLibraryUsageDescription</key>
<string>This app needs access to your photo library to automatically upload photos to SharePoint.</string>
<key>NSPhotoLibraryAddUsageDescription</key>
<string>This app needs access to save photos to your library.</string>
<key>UIBackgroundModes</key>
<array>
    <string>fetch</string>
    <string>processing</string>
</array>
```

## Step 4: Add MSAL Dependency via Swift Package Manager

1. In Xcode, select **File > Add Package Dependencies**
2. Enter the URL: `https://github.com/AzureAD/microsoft-authentication-library-for-objc`
3. Click **Add Package**
4. Select version 1.2.0 or later
5. Click **Add Package**
6. Ensure **MSAL** is added to your PhotoUpload target

## Step 5: Configure App Capabilities

1. Select your project in the navigator
2. Select the **PhotoUpload** target
3. Go to the **Signing & Capabilities** tab
4. Click **+ Capability** and add:
   - **Background Modes**: Check "Background fetch" and "Background processing"
5. Update the bundle identifier to match your organization

## Step 6: Configure Azure AD App Registration

### Register App in Azure Portal

1. Go to [Azure Portal](https://portal.azure.com)
2. Navigate to **Azure Active Directory > App registrations**
3. Click **New registration**
4. Configure:
   - **Name**: PhotoUpload
   - **Supported account types**: Accounts in this organizational directory only (Single tenant)
   - **Redirect URI**: Select "iOS (macOS)" and enter: `msauth.com.yourcompany.PhotoUpload://auth`
5. Click **Register**

### Configure API Permissions

1. In the registered app, go to **API permissions**
2. Click **+ Add a permission**
3. Select **Microsoft Graph**
4. Select **Application permissions** (not delegated)
5. Add these permissions:
   - `Files.ReadWrite.All`
   - `Sites.ReadWrite.All`
6. Click **Add permissions**
7. Click **Grant admin consent** for your organization

### Get Configuration Values

1. In the app registration, note down:
   - **Application (client) ID**
   - **Directory (tenant) ID**
   - **Tenant ID** (same as Directory ID)

## Step 7: Update AuthenticationManager Configuration

Open `Models/AuthenticationManager.swift` and update these values:

```swift
private let clientId = "YOUR_CLIENT_ID"  // Replace with your Azure AD client ID
private let tenantId = "YOUR_TENANT_ID"  // Replace with your Azure AD tenant ID
private let authority = "https://login.microsoftonline.com/YOUR_TENANT_ID"
private let redirectUri = "msauth.com.yourcompany.PhotoUpload://auth"
```

## Step 8: Update Background Task Identifier

Open `Services/BackgroundUploadManager.swift` and update:

```swift
private let backgroundTaskIdentifier = "com.yourcompany.PhotoUpload.backgroundUpload"
```

Replace `com.yourcompany` with your actual bundle identifier prefix.

## Step 9: Configure URL Scheme

1. In Xcode, select your project
2. Select the **Info** tab
3. Under **URL Types**, click **+**
4. Configure:
   - **Identifier**: com.yourcompany.PhotoUpload
   - **URL Schemes**: `msauth.com.yourcompany.PhotoUpload`
5. This is required for MSAL authentication callback

## Step 10: Build and Test

1. Select a simulator or physical device
2. Click the **Run** button (⌘R)
3. The app should launch and show the login screen
4. Test the authentication flow
5. Configure SharePoint settings
6. Test photo upload functionality

## Troubleshooting

### Build Errors

- **MSAL not found**: Ensure MSAL package is properly added via SPM
- **Missing imports**: Check that all necessary frameworks are imported
- **Info.plist errors**: Ensure all required keys are present

### Authentication Issues

- **Invalid redirect URI**: Ensure it matches Azure AD configuration exactly
- **Permissions not granted**: Ensure admin consent is granted for API permissions
- **Client ID/Tenant ID**: Double-check these values in AuthenticationManager

### Photo Library Access

- **Permission denied**: Ensure NSPhotoLibraryUsageDescription is in Info.plist
- **No photos found**: Ensure the device/simulator has photos in the camera roll

### SharePoint Upload Issues

- **401 Unauthorized**: Check that access token is valid and permissions are correct
- **404 Not Found**: Verify SharePoint site URL and document library name
- **403 Forbidden**: Ensure user has write permissions to the SharePoint library

## Project Structure Reference

After setup, your Xcode project should look like:

```
PhotoUpload/
├── PhotoUploadApp.swift
├── ContentView.swift
├── AppDelegate.swift
├── Models/
│   ├── AuthenticationManager.swift
│   └── SettingsManager.swift
├── Views/
│   ├── LoginView.swift
│   └── SettingsView.swift
├── Services/
│   ├── UploadManager.swift
│   ├── SharePointClient.swift
│   └── BackgroundUploadManager.swift
├── Info.plist
└── Package.swift (optional, for SPM reference)
```

## Next Steps

1. Test on a physical device for photo library access
2. Configure your SharePoint site URL in the app settings
3. Test automatic photo upload when new photos are added
4. Test background upload functionality
5. Verify duplicate detection works correctly
