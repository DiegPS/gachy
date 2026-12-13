# Microsoft Store Release Checklist

## Automated release gates

- [x] `flutter analyze` reports no diagnostics.
- [x] `flutter test` passes all non-environment-dependent tests.
- [ ] Add a GitHub Actions Windows workflow; the new repository currently has no workflow.
- [ ] Confirm GitHub Actions retains each verified Windows x64 release bundle for 14 days.
- [ ] Local-machine acceptance passes against two real UIDs without mutating the production database.
- [x] Genshin live-network acceptance resolves current banners/artwork and performs an isolated incremental import.
- [ ] Repeat local-cache and live-network acceptance with real Honkai: Star Rail and Zenless Zone Zero accounts.
- [x] The release/MSIX payload contains no demo account markers or persisted authkey values.
- [x] `flutter build windows --release` succeeds.
- [x] `dart run msix:create --store` produces the final-identity Partner Center MSIX.
- [ ] Windows App Certification Kit passes the final Partner Center package.

Latest Partner Center package evidence (2026-12-12):

- Package: `build/windows/x64/runner/Release/gachy.msix`
- Size: 20,441,753 bytes
- SHA-256: `B07EFB168157F87A01CCF6D913842852E4C448F87D73E53AC6CA105019FEE461`
- Identity: `DiegPS.Gachy`
- Publisher: `CN=6BE6AE18-C648-4E5F-8FDA-7901A0B883EF`
- Publisher display name: `DiegPS`
- Signature status: unsigned, as required before Partner Center applies Store signing.
- Payload filename inspection: no database, log, environment, or demo files found.
- WACK is installed, but it requires administrator elevation and an active user
  session. Run `powershell -ExecutionPolicy Bypass -File tool/run_wack.ps1`
  from an elevated terminal against the final-identity package.

## Partner Center identity

- [x] Reserve the final product name.
- [x] Replace `Gachy.Local` with the exact Package/Identity/Name.
- [x] Replace `CN=Gachy Contributors` with the exact Package/Identity/Publisher.
- [x] Replace the publisher display name with the exact Partner Center value.
- [x] Set `store: true` and generate the Store package.

These values were copied from Partner Center on 2026-09-12. They must remain
identical in every Store package; Microsoft assigns them to the reserved product.

- Package family name: `DiegPS.Gachy_5r15ntm5fnab6`
- Package SID: `S-1-15-2-2248793740-2859375360-2531041698-844069649-582969423-794936607-3098158998`
- Store ID: `9NWCNP6LW870`

## Listing and policy

- [x] Prepare publication-ready English and Spanish listing copy in `STORE_LISTING.md`.
- [x] Create the public GitHub repository at `DiegPS/gachy` and publish `PRIVACY.md`.
- [ ] Enable public issue creation (or provide a support email/page); the current GitHub Issues page says issue creation is restricted.
- [x] Generate final sanitized screenshots for English and Spanish listings.
- [x] Upload the prepared screenshots to both Partner Center listings.
- [x] Complete category, markets, pricing, and certification notes.
- [x] Accept the IARC terms to finish the age rating.
- [x] Upload the package and submit for certification (submitted 2026-12-12).
- [x] Include the unofficial HoYoverse disclaimer and third-party notices.

Prepared public publication fields:

- Privacy policy: `https://github.com/DiegPS/gachy/blob/main/PRIVACY.md`
- Support: `https://github.com/DiegPS/gachy/issues`
- The privacy endpoint is public. Verify the chosen support channel accepts requests before submission.
- Twelve sanitized 1920 × 1080 screenshots are ready under
  `store_assets/screenshots/en-US` and `store_assets/screenshots/es-MX`.

Pre-rebrand functional evidence (2026-09-10; repeat before final Gachy submission):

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

- [ ] Install the MSIX on a Windows user profile with no existing Gachy data.
- [ ] Confirm empty state contains no demo accounts or wishes.
- [ ] Import one real account, close the game, restart Gachy, and verify incremental synchronization.
- [ ] Add a second UID and verify synchronization never mixes or silently switches accounts.
- [ ] Exercise expired authkey, no network, corrupt cache, and HoYoverse rate-limit messages.
- [ ] Export UIGF and full archive, restore both, and compare counts and hashes.
- [ ] Switch System/Dark/Light and English/Spanish without stale colors or untranslated release-critical controls.
- [ ] Validate keyboard navigation, high DPI, minimum window size, and that tooltip hover produces no AX3 errors.
- [ ] Do not declare the app as accessible in the Store listing while Windows UI Automation is intentionally disabled in `flutter_window.cpp`.
- [ ] Confirm a clean Gachy 1.0 installation creates canonical schema 1 directly,
      with no pre-release migration or legacy-brand data path.
- [ ] Capture at least one truthful HSR/ZZZ or game-selection screenshot if the
      Store description advertises all three games; the existing twelve images
      show the Genshin experience only.
