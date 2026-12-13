# Gachy

Gachy is an unofficial, local-first HoYoverse gacha-history companion for
Windows. It imports and isolates Genshin Impact Wishes, Honkai: Star Rail Warps,
and Zenless Zone Zero Signal Searches in SQLite, calculates pity per game and
pool, and provides history and statistics without uploading the user's database
or authentication material to a Gachy server. Planning and resource tracking
remain Genshin-specific for now.

## Privacy and data flow

- The SQLite database and backups remain on the user's computer.
- Automatic import reads the URL cached by the selected game's in-client history WebView and sends its temporary `authkey` only to that game's exact allowlisted HoYoverse endpoint.
- Authentication material is held only for the duration of an import and is sanitized from errors and logs.
- Reference metadata and artwork can be downloaded from the sources listed in [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).
- There is no analytics, advertising SDK, account registration, or Gachy cloud service.

See [PRIVACY.md](PRIVACY.md) for the complete policy.

## Development

```powershell
flutter pub get
flutter analyze
flutter test
flutter build windows
```

Create a local test MSIX:

```powershell
dart run msix:create
```

The normal `lib/main.dart` entrypoint never links demonstration repositories or
sample accounts. For UI development with isolated fixture data, use the
separate entrypoint:

```powershell
flutter run -t lib/main_demo.dart
```

The `msix_config` identity matches the Gachy product reserved in Partner Center.
Build, test, and generate the final Store package with:

```powershell
powershell -ExecutionPolicy Bypass -File tool/build_store_msix.ps1
```

To also run WACK, launch PowerShell as administrator and add `-RunWack`.
The script writes the upload-ready MSIX and its SHA-256 checksum under
`build/windows/x64/runner/Release`.

### Windows accessibility status

Windows UI Automation is intentionally disabled at the runner boundary. This
avoids the upstream Flutter Windows AXTree corruption triggered by replacing
Material tooltip overlays during hover (Flutter issue #182444). Do not mark the
Microsoft Store listing as accessible while this workaround is enabled. The
normal keyboard experience, display scaling, and visual contrast remain release
acceptance requirements.

## Release evidence

The release checklist is maintained in [STORE_RELEASE_CHECKLIST.md](STORE_RELEASE_CHECKLIST.md), with prepared Partner Center fields in [STORE_SUBMISSION_METADATA.md](STORE_SUBMISSION_METADATA.md). Licensing and third-party attribution are in [LICENSE](LICENSE) and [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md). See [SUPPORT.md](SUPPORT.md), [SECURITY.md](SECURITY.md), and [PRIVACY.md](PRIVACY.md) before sharing diagnostics or account data.

Genshin Impact, Honkai: Star Rail, Zenless Zone Zero, and related artwork are
trademarks or copyrighted works of HoYoverse. This project is unofficial and is
not affiliated with or endorsed by HoYoverse.
