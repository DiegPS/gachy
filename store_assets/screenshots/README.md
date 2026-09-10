# Microsoft Store screenshots

These screenshots are generated from isolated synthetic fixtures at 1920 ×
1080. No production database, real UID, authkey, local username, or filesystem
path is rendered.

Regenerate both localized sets through the real Windows Flutter engine with:

```powershell
flutter test integration_test/store_screenshots_test.dart -d windows
```

The integration harness uses the real platform renderer and system fonts. Normal
CI does not regenerate or compare Store artwork.
