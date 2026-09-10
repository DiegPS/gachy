# Microsoft Store Release Checklist

## Automated release gates

- [x] `flutter analyze` reports no diagnostics.
- [x] `flutter test` passes all non-environment-dependent tests.
- [x] GitHub Actions repeats formatting, analysis, tests, and the Windows release build on every change to `main`.
- [x] GitHub Actions retains each verified Windows x64 release bundle for 14 days.
- [x] Local-machine acceptance passes against two real UIDs without mutating the production database.
- [x] Live-network acceptance resolves current banners/artwork and performs an isolated incremental HoYoverse import.
- [x] The release/MSIX payload contains no demo account markers or persisted authkey values.
- [x] `flutter build windows --release` succeeds.
- [x] `dart run msix:create` produces an installable local MSIX.
- [ ] Windows App Certification Kit passes the final Partner Center package.

Latest local package evidence (2026-09-10):

- Package: `build/windows/x64/runner/Release/wishi.msix`
- Size: 19,350,717 bytes
- SHA-256: `DA5F1DEDD4E764BC19B5EF0FE09794393B7F179D037CFF094DCAF5CC4C853D8C`
- Current local certificate: self-signed MSIX testing certificate; expected to be untrusted and not suitable for Store submission.
- WACK is installed, but the local run did not start because its required administrator elevation was cancelled. Re-run from an elevated terminal after applying the final Partner Center identity.

## Partner Center identity

- [ ] Reserve the final product name.
- [ ] Replace `Wishi.Local` with the exact Package/Identity/Name.
- [ ] Replace `CN=Wishi Contributors` with the exact Package/Identity/Publisher.
- [ ] Replace the publisher display name with the exact Partner Center value.
- [ ] Set `store: true` and generate the Store package.

These three identity values cannot be invented locally; Microsoft assigns them to the reserved product.

## Listing and policy

- [x] Prepare publication-ready English and Spanish listing copy in `STORE_LISTING.md`.
- [x] Publish `PRIVACY.md` at a public HTTPS URL and add the final support contact.
- [ ] Upload final screenshots for English and Spanish listings.
- [ ] Complete category, age rating, markets, pricing, and certification notes.
- [x] Include the unofficial HoYoverse disclaimer and third-party notices.

Public publication fields verified on 2026-09-10:

- Privacy policy: `https://github.com/DiegPS/wishi/blob/main/PRIVACY.md`
- Support: `https://github.com/DiegPS/wishi/issues`
- Both endpoints returned HTTP 200 before this release update was committed.

Latest real-machine acceptance evidence (2026-09-10):

- Two local accounts and 2,315 persisted wishes were audited read-only.
- Canonical identity resolution covered 2,315 of 2,315 wishes.
- No persisted credential leak was detected.
- The expired HoYoverse session produced the intended actionable message and did not modify the production database.
- Current character and weapon banner artwork resolved successfully through the live reference pipeline.
- Partner Center choices and certification notes are prepared in `STORE_SUBMISSION_METADATA.md`; the final IARC result and market submission still require Partner Center.
- The Release executable was launched with isolated user, local-app-data, and roaming-app-data directories; its schema-11 database contained 0 accounts, 0 wishes, and 0 demo markers.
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
- [ ] Upgrade over the previous internal schema and confirm wishes, planner data, Fate Points, and checkpoints survive.
