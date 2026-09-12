# Gachy Privacy Policy

Effective date: September 9, 2026

Gachy is an unofficial, local-first desktop application. It does not operate a user-account service, advertising platform, analytics service, or cloud database.

## Data stored on the device

Gachy stores Genshin Impact account identifiers, wish records, planner targets, resource balances, settings, synchronization evidence, and backups in the user's local Windows application-data directory. The user can export, restore, or delete this information from the application.

## Automatic Wish History synchronization

At application launch and when the user manually requests synchronization, Gachy reads the local cache created by Genshin Impact's Wish History WebView. A temporary HoYoverse `authkey` may be extracted in memory and transmitted only to the corresponding HoYoverse Wish History endpoint over HTTPS to retrieve the account's wish records. Gachy does not persist that key in its database, backups, logs, interface, or clipboard. If the cached session is still valid, synchronization can work while the game is closed; otherwise the application asks the user to open Wish History in Genshin once to refresh it.

## External network requests

The application may contact:

- HoYoverse Wish History endpoints, when importing wishes.
- UIGF CurrentBannerWatcher on GitHub, for current banner reference data.
- Enka.Network, Project Amber/Yatta, and Nanoka-compatible asset endpoints, for character and weapon metadata or artwork.

Those services receive ordinary connection information such as the user's IP address and may apply their own privacy policies. Gachy does not add a tracking identifier to these requests.

## Sharing and sale

Gachy does not sell personal data and does not transmit the local SQLite database or backups to a Gachy-operated server. Exported files remain under the user's control.

## Retention and deletion

Local records remain until the user deletes the relevant account, restores another archive, purges cached artwork, or uninstalls the application and removes its application-data directory. Removing an expired HoYoverse key is automatic because keys are never persisted by Gachy.

## Children and sensitive information

Gachy is a utility for game statistics and is not designed to collect real names, payment information, contacts, precise location, or communications.

## Changes and contact

Material policy changes will be included with an application update. Questions,
support requests, and privacy requests can be submitted through the public
[Gachy issue tracker](https://github.com/DiegPS/gachy/issues).

The current public version of this policy is available at
https://github.com/DiegPS/gachy/blob/main/PRIVACY.md.

Genshin Impact is a product of HoYoverse. Gachy is unofficial and is not affiliated with or endorsed by HoYoverse.
