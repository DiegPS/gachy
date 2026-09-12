# Gachy Privacy Policy

Effective date: September 12, 2026

Gachy is an unofficial, local-first desktop application. It does not operate a user-account service, advertising platform, analytics service, or cloud database.

## Data stored on the device

Gachy stores account identifiers and gacha records for Genshin Impact, Honkai:
Star Rail, and Zenless Zone Zero, together with settings, synchronization
evidence, and backups, in the user's local Windows application-data directory.
Genshin profiles may additionally contain planner targets and resource
balances. The user can export, restore, or delete this information from the
application.

## Automatic game-history synchronization

At application launch and when the user manually requests synchronization,
Gachy reads the local cache created by the selected game's history WebView. A
temporary HoYoverse `authkey` may be extracted in memory and transmitted only
to the matching, allowlisted HoYoverse HTTPS endpoint to retrieve that game's
records. Gachy does not persist that key in its database, backups, logs,
interface, or clipboard. If the cached session is still valid, synchronization
can work while the game is closed; otherwise Gachy asks the user to open Wish
History, Warp History, or Signal Search History in the selected game once.

## External network requests

The application may contact:

- The matching HoYoverse gacha-history endpoint for the selected game, when importing records.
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

Genshin Impact, Honkai: Star Rail, and Zenless Zone Zero are products of
HoYoverse. Gachy is unofficial and is not affiliated with or endorsed by
HoYoverse.
