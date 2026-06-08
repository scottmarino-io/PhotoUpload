# Photo Upload - iOS SharePoint Photo Uploader

An iOS application that automatically uploads all photos from a user's camera roll to a configurable SharePoint site, organized by date.

## Features

- **Automatic Photo Upload**: Monitors photo library for new photos and uploads them automatically
- **SharePoint Integration**: Uploads to configurable SharePoint site with date-based folder organization (YYYY/MM/DD)
- **MSAL Authentication**: Secure authentication using Microsoft Authentication Library
- **Background Uploads**: Supports background processing for uploads when app is not active
- **Duplicate Detection**: Skips duplicate photos using file hash comparison
- **Minimal UI**: Simple settings page for configuration
- **Photos Preserved**: Photos remain on device after upload

## Requirements

- iOS 18.0+
- Xcode 15.0+
- SharePoint site with appropriate permissions
- Azure AD app registration

## Setup

### Azure AD Configuration

1. Register a new app in Azure AD
2. Configure the following in `AuthenticationManager.swift`:
   - `clientId`: Your Azure AD app client ID
   - `tenantId`: Your Azure AD tenant ID
   - `authority`: Your Azure AD authority URL
   - `redirectUri`: Your app's redirect URI (e.g., `msauth.com.yourcompany.PhotoUpload://auth`)

3. Grant the following API permissions:
   - Microsoft Graph: `Files.ReadWrite.All`
   - SharePoint: `Sites.ReadWrite.All`

### App Configuration

1. Update the bundle identifier in Xcode to match your organization
2. Configure the default SharePoint site URL in the app settings
3. Update the background task identifier in `BackgroundUploadManager.swift` to match your bundle identifier

### Building the App

1. Open the project in Xcode
2. Add MSAL dependency via Swift Package Manager:
   - File > Add Package Dependencies
   - Enter: `https://github.com/AzureAD/microsoft-authentication-library-for-objc`
   - Select version 1.2.0 or later
3. Build and run on a physical device or simulator

## Usage

1. Launch the app and sign in with your Microsoft account
2. Configure your SharePoint site URL in the settings
3. The app will automatically start uploading photos
4. Monitor upload progress in the settings page
5. Use "Upload Now" to trigger manual uploads

## Project Structure

```
PhotoUpload/
├── PhotoUploadApp.swift          # Main app entry point
├── ContentView.swift              # Root view controller
├── Models/
│   ├── AuthenticationManager.swift  # MSAL authentication
│   └── SettingsManager.swift         # App settings management
├── Views/
│   ├── LoginView.swift               # Sign-in interface
│   └── SettingsView.swift            # Settings and status UI
├── Services/
│   ├── UploadManager.swift           # Photo upload orchestration
│   ├── SharePointClient.swift        # SharePoint API client
│   └── BackgroundUploadManager.swift # Background task management
└── Info.plist                       # App configuration
```

## Security Considerations

- Access tokens are stored securely in the Keychain
- Photo library access requires user permission
- SharePoint credentials are managed through MSAL
- All network communication uses HTTPS

## Troubleshooting

### Authentication Issues
- Verify Azure AD app registration is correct
- Check that redirect URI matches app configuration
- Ensure API permissions are granted in Azure AD

### Upload Failures
- Verify SharePoint site URL is correct
- Check network connectivity
- Ensure user has write permissions to the SharePoint library
- Review console logs for specific error messages

### Background Uploads Not Working
- Ensure background modes are enabled in capabilities
- Check that background task identifier matches bundle identifier
- Verify device is not in low power mode

## Future Enhancements

- Selective photo upload (user can exclude photos)
- Multiple SharePoint site support
- Upload progress notifications
- Photo compression options
- Upload scheduling (e.g., WiFi only)
- Detailed upload history and logs

## License

Copyright © 2026. All rights reserved.
