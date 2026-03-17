# Quick Start Guide - MedSync Pro

This guide will help you get MedSync Pro up and running in minutes.

---

## 🚀 5-Minute Quick Start

### Step 1: Open the Project

```bash
# If you haven't already created it in Xcode, you'll need to:
# 1. Open Xcode
# 2. Create New Project → iOS → App
# 3. Name it "MedSyncPro"
# 4. Save it in your desired location
```

### Step 2: Copy All Files

All the necessary files have been created for you. They're organized in the following structure:

```
/repo/
├── App/MedSyncProApp.swift
├── Core/
│   ├── Domain/Entities/
│   ├── Data/
│   ├── Network/
│   ├── Security/
│   ├── HealthKit/
│   ├── Persistence/
│   └── DI/
├── DesignSystem/
├── Features/
│   ├── Onboarding/
│   ├── Auth/
│   ├── Dashboard/
│   ├── Appointments/
│   ├── HealthVitals/
│   ├── Prescriptions/
│   └── Settings/
└── Resources/
```

### Step 3: Update Your Xcode Project

1. **Delete the default ContentView.swift** - We've created a better structure
2. **Add all the files** to your Xcode project by dragging them from the `/repo` folder

### Step 4: Configure Info.plist

Add these keys to your `Info.plist`:

```xml
<key>NSHealthShareUsageDescription</key>
<string>MedSync Pro needs access to your health data to track vitals.</string>

<key>NSHealthUpdateUsageDescription</key>
<string>MedSync Pro needs permission to save health data.</string>

<key>NSFaceIDUsageDescription</key>
<string>We use Face ID to securely access your account.</string>

<key>NSCameraUsageDescription</key>
<string>Camera access is needed for document scanning.</string>
```

### Step 5: Enable Capabilities

1. Select your project in Xcode
2. Go to **Signing & Capabilities** tab
3. Click **+ Capability** and add:
   - ✅ HealthKit
   - ✅ Keychain Sharing

### Step 6: Build & Run! 🎉

Press **⌘ + R** to build and run the app.

---

## 🎯 What You'll See

### First Launch - Onboarding

The app will show a beautiful 3-page onboarding:
1. **Track Health** - Monitor vitals
2. **Consult Doctors** - Connect with professionals
3. **AI Symptom Check** - Get instant insights

### Login Screen

Demo credentials:
- **Email**: john.doe@example.com
- **Password**: password123

(Note: These work with mock data)

### Dashboard

After login, you'll see:
- ✅ Personalized greeting
- ✅ Next appointment countdown
- ✅ Health vitals summary (Heart Rate, O2, Steps, Sleep)
- ✅ Quick action buttons
- ✅ Daily health tip

### Explore the App

Navigate through the tabs:
- 🏠 **Dashboard** - Health overview
- 📅 **Appointments** - View and manage appointments
- ❤️ **Vitals** - Detailed health metrics
- 💊 **Prescriptions** - Medication management
- ⚙️ **Settings** - App configuration

---

## 🧪 Testing the App

### Test Biometric Authentication

1. Go to **Settings** → Enable Face ID / Touch ID
2. Logout
3. Login again - you'll be prompted for biometric auth

### Test HealthKit (Requires Physical Device)

1. Go to **Vitals** tab
2. Tap the HealthKit icon (top right)
3. Grant permissions
4. Health data will sync automatically

### Test Appointments

1. Go to **Appointments** tab
2. View upcoming and past appointments
3. Use search to filter
4. Pull to refresh

---

## 🔧 Troubleshooting

### Build Errors

**Issue**: "Cannot find type 'Patient' in scope"
- **Fix**: Make sure all files from `/repo/Core/Domain/Entities/` are added to your project

**Issue**: "Module 'HealthKit' not found"
- **Fix**: Enable HealthKit capability in Signing & Capabilities

**Issue**: Missing Swift Package Dependencies
- **Fix**: Add packages via File → Add Packages:
  - Quick/Nimble (testing)
  - Lottie (animations)

### Runtime Issues

**Issue**: App crashes on launch
- **Fix**: Check that `MedSyncProApp.swift` is set as your `@main` entry point

**Issue**: HealthKit not working
- **Fix**: HealthKit only works on physical devices, not simulator

**Issue**: Biometric auth not available
- **Fix**: Ensure you've added Face ID permission to Info.plist

---

## 📱 Running on Device

### Requirements

- ✅ Apple Developer Account (free tier works)
- ✅ iOS 16.0+ device
- ✅ Xcode 15.0+

### Steps

1. Connect your iPhone/iPad
2. Select your device in Xcode
3. Go to **Signing & Capabilities**
4. Select your Team
5. Press **⌘ + R** to run

---

## 🎨 Customization

### Change App Colors

Edit `/repo/DesignSystem/DSColors.swift`:

```swift
static let primary = Color.blue  // Change to your brand color
static let secondary = Color.purple
```

### Modify Mock Data

Edit the mock data in entity files:
- `/repo/Core/Domain/Entities/Patient.swift`
- `/repo/Core/Domain/Entities/Appointment.swift`
- etc.

### Connect to Real API

1. Update `APIClient.swift` base URL:
```swift
private let baseURL = URL(string: "https://your-api.com/v1")!
```

2. Remove mock data fallbacks in `provideMockData()`

---

## 📚 Next Steps

### Add More Features

Check out `IMPLEMENTATION_ROADMAP.md` for planned features:
- 🔜 Appointment booking flow
- 🔜 Interactive vital charts with Swift Charts
- 🔜 AI Symptom Checker with Core ML
- 🔜 Video consultations

### Write Tests

Create tests in the `Tests/` folder:

```swift
import Testing
@testable import MedSyncPro

@Suite("Dashboard Tests")
struct DashboardTests {
    @Test("Dashboard loads vitals")
    func testLoadVitals() async throws {
        let viewModel = DashboardViewModel()
        await viewModel.loadData()
        
        #expect(!viewModel.vitalsSummary.isEmpty)
    }
}
```

### Deploy to TestFlight

1. Archive your app (Product → Archive)
2. Upload to App Store Connect
3. Submit for TestFlight review
4. Share with beta testers

---

## 🆘 Get Help

- 📖 Read the full [README.md](README.md)
- 🗺️ Check [IMPLEMENTATION_ROADMAP.md](IMPLEMENTATION_ROADMAP.md)
- 🐛 Report issues on GitHub
- 💬 Join our community (coming soon)

---

## 🎉 You're All Set!

Congratulations! You now have a fully functional healthcare telemedicine app.

**Happy coding! 🚀**

---

*Last updated: March 15, 2026*
