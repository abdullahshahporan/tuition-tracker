# Quick Start Guide 🚀

## Prerequisites
- Flutter SDK installed
- Android Studio or VS Code with Flutter extensions
- Java 17 or higher (required for Gradle)
- Android device or emulator

## Installation Steps

### 1. Install Dependencies
```bash
flutter pub get
```

### 2. Check Flutter Setup
```bash
flutter doctor
```

### 3. Run the App
```bash
flutter run
```

## Fixing Java Version Issue

If you encounter "Java 11 is not supported" error:

### Option 1: Set JAVA_HOME (Recommended)
Find your Java 17+ installation and set it as JAVA_HOME:

**Windows (PowerShell)**:
```powershell
$env:JAVA_HOME = "C:\Program Files\Java\jdk-17"
```

**Windows (Command Prompt)**:
```cmd
set JAVA_HOME=C:\Program Files\Java\jdk-17
```

### Option 2: Update gradle.properties
Add this line to `android/gradle.properties`:
```properties
org.gradle.java.home=C:\\Program Files\\Java\\jdk-17
```

### Option 3: Install Java 17
Download from: https://adoptium.net/

## Building for Release

### Android APK
```bash
flutter build apk --release
```

### Android App Bundle (for Play Store)
```bash
flutter build appbundle --release
```

## Troubleshooting

### Clear Build Cache
```bash
flutter clean
flutter pub get
flutter run
```

### Reset Gradle Cache
```bash
cd android
./gradlew clean
cd ..
flutter run
```

### Permission Issues
Make sure these permissions are in `AndroidManifest.xml`:
- `android.permission.CALL_PHONE`
- Phone intent queries (DIAL, CALL)

## Features to Test

1. ✅ **Add Student**: Tap the floating action button
2. ✅ **Call Student**: Tap green call button on student card
3. ✅ **Mark Attendance**: Tap on student → Mark Attendance
4. ✅ **Manage Notes**: Swipe student card left
5. ✅ **Edit/Delete**: Swipe student card right
6. ✅ **View Details**: Tap on student card
7. ✅ **Salary Tracking**: Navigate to Salary tab
8. ✅ **Smooth Navigation**: Switch between tabs
9. ✅ **Hero Animation**: Watch avatar animation when opening details

## Keyboard Shortcuts (VS Code)

- `F5` - Run with debugging
- `Shift + F5` - Stop debugging
- `Ctrl + F5` - Run without debugging
- `r` (in terminal) - Hot reload
- `R` (in terminal) - Hot restart
- `q` (in terminal) - Quit

## Performance Tips

- Run on release mode for best performance
- Use profile mode to check performance: `flutter run --profile`
- Check memory usage: `flutter run --trace-skia`

## Getting Help

- Check `IMPROVEMENTS.md` for all changes made
- Flutter docs: https://docs.flutter.dev
- Provider docs: https://pub.dev/packages/provider

---

Happy coding! 🎉
