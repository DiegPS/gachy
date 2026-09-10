# Microsoft Store Release Checklist

## Automated release gates

- [x] `flutter analyze` reports no diagnostics.
- [x] `flutter test` passes all non-environment-dependent tests.
- [x] GitHub Actions repeats formatting, analysis, tests, and the Windows release build on every change to `main`.
- [x] GitHub Actions retains each verified Windows x64 release bundle for 14 days.
- [ ] Local-machine acceptance passes against two real UIDs without mutating the production database.
- [x] Live-network acceptance resolves current banners/artwork and performs an isolated incremental HoYoverse import.
- [x] The release/MSIX payload contains no demo account markers or persisted authkey values.
- [x] `flutter build windows --release` succeeds.
- [x] `dart run msix:create --store` produces the final-identity Partner Center MSIX.
- [ ] Windows App Certification Kit passes the final Partner Center package.

Latest Partner Center package evidence (2026-09-10):

- Package: `build/windows/x64/runner/Release/wishi.msix`
- Size: 19,341,261 bytes
- SHA-256: `E3DCC6B3A76C6A93CED647798DE045A0F01A8E54AB35D934358A640D52B293C9`
- Identity: `DiegPS.Wishi`
- Publisher: `CN=6BE6AE18-C648-4E5F-8FDA-7901A0B883EF`
- Publisher display name: `DiegPS`
- Signature status: unsigned, as required before Partner Center applies Store signing.
- Payload inspection: 119 files; no production UID, authkey value, local username, or demo-account marker found.
- WACK is installed, but it requires administrator elevation and an active user
  session. Run `powershell -ExecutionPolicy Bypass -File tool/run_wack.ps1`
  from an elevated terminal against the final-identity package.

## Partner Center identity

- [x] Reserve the final product name.
- [x] Replace `Wishi.Local` with the exact Package/Identity/Name.
- [x] Replace `CN=Wishi Contributors` with the exact Package/Identity/Publisher.
- [x] Replace the publisher display name with the exact Partner Center value.
- [x] Set `store: true` and generate the Store package.

These values were copied from Partner Center on 2026-09-10. They must remain
identical in every Store package; Microsoft assigns them to the reserved product.

## Listing and policy

- [x] Prepare publication-ready English and Spanish listing copy in `STORE_LISTING.md`.
- [x] Publish `PRIVACY.md` at a public HTTPS URL and add the final support contact.
- [x] Generate final sanitized screenshots for English and Spanish listings.
- [ ] Upload the prepared screenshots to both Partner Center listings.
- [ ] Complete category, age rating, markets, pricing, and certification notes.
- [x] Include the unofficial HoYoverse disclaimer and third-party notices.

Public publication fields verified on 2026-09-10:

- Privacy policy: `https://github.com/DiegPS/wishi/blob/main/PRIVACY.md`
- Support: `https://github.com/DiegPS/wishi/issues`
- Both endpoints returned HTTP 200 before this release update was committed.
- Twelve sanitized 1920 × 1080 screenshots are ready under
  `store_assets/screenshots/en-US` and `store_assets/screenshots/es-MX`.

Latest real-machine acceptance evidence (2026-09-10):

- One local account and 1,140 persisted wishes were audited read-only.
- SQLite integrity, foreign keys, account isolation, external IDs, sync
  checkpoints, and the two automatic recovery points passed on 2026-09-10.
- No persisted credential leak was detected.
- The expired HoYoverse session produced the intended actionable message and did not modify the production database.
- Current character and weapon banner artwork resolved successfully through the live reference pipeline.
- Partner Center choices and certification notes are prepared in `STORE_SUBMISSION_METADATA.md`; the final IARC result and market submission still require Partner Center.
- The Release executable was launched with isolated user, local-app-data, and roaming-app-data directories; its canonical schema-1 database contained 0 accounts, 0 wishes, and 0 demo markers.
- Clean-release database verification is repeatable with `dart run tool/verify_clean_database.dart <database>`.

## Clean-machine acceptance

- [ ] Install the MSIX on a Windows user profile with no existing Wishi data.
- [ ] Confirm empty state contains no demo accounts or wishes.
- [ ] Import one real account, close the game, restart Wishi, and verify incremental synchronization.
- [ ] Add a second UID and verify synchronization never mixes or silently switches accounts.
- [ ] Exercise expired authkey, no network, corrupt cache, and HoYoverse rate-limit messages.
- [ ] Export UIGF and full archive, restore both, and compare counts and hashes.
- [ ] Switch System/Dark/Light and English/Spanish without stale colors or untranslated release-critical controls.
- [ ] Validate keyboard navigation, high DPI, minimum window size, and that tooltip hover produces no AX3 errors.
- [ ] Do not declare the app as accessible in the Store listing while Windows UI Automation is intentionally disabled in `flutter_window.cpp`.
- [ ] Confirm a clean Wishi 1.0 installation creates canonical schema 1 directly,
      with no pre-release migration or legacy-brand data path.
