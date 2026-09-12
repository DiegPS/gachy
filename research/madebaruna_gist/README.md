# MadeBaruna Genshin script audit

Reviewed on 2026-09-12. All PowerShell files in this directory were downloaded
as inert text and were not executed.

Source gist: <https://gist.github.com/MadeBaruna/1d75c1d37d19eca71591ec8a31178235>

## Timeline finding

GitHub's gist metadata reported `updated_at` activity on 2026-09-11, but its
revision history identifies the newest file revision as
`0a2901697f0f1dd9899971c68c03243e240f22fb`, committed on 2024-07-30. Recent
“active” metadata therefore does not represent a new `getlink.ps1` revision.

The command shown in the gist README does not use that newest revision. It pins
`702e34117b07294e6959928963b76cfdafdd94f3`, from 2022-09-22.

## Pinned 2022 script versus current 2024 script

The script changed in five operationally important areas:

1. Global API host changed from `hk4e-api-os.hoyoverse.com` to
   `public-operation-hk4e-sg.hoyoverse.com`.
2. China API host changed from `hk4e-api.mihoyo.com` to
   `public-operation-hk4e.mihoyo.com`.
3. API path changed from `event/gacha_info/api/getGachaLog` to
   `gacha_info/api/getGachaLog`.
4. Cache lookup changed from the legacy unversioned
   `webCaches/Cache/Cache_Data/data_2` path to the newest version directory.
5. Cache matching changed from the page-specific `e20190909gacha-v2` marker to
   the more stable `webview_gacha` marker.

## Files and hashes

| File | Meaning | SHA-256 |
|---|---|---|
| `getlink_702e341.ps1` | Revision pinned by the README command | `E73225AFE8EF0F6E895FA32F643CD801174FCAFBD60EB21FC201DEB7A5E19344` |
| `getlink_0a29016.ps1` | Latest revision according to GitHub history | `C80AA2A86FE81E2D77936126280279B585389150C23CDC02E487332532B8F7F0` |
| `getlink_latest.ps1` | Raw default revision at audit time | `C80AA2A86FE81E2D77936126280279B585389150C23CDC02E487332532B8F7F0` |
| `getlink_bcb3d8b.ps1` | Revision immediately before latest | `8D41B40369EBB389BDA0D8274B3AC4E2DE8351B3BF7C5C266C387483BC87D1A4` |

The raw default file and the latest history revision have identical hashes.

## Relationship to Gachy

Gachy already implements the current hosts, current API path, versioned cache
lookup, Global/YuanShen log detection, and `webview_gacha` URL recognition. It is
also safer than the script because it validates candidates internally and never
prints or copies the authkey.

This script only obtains a Wish History URL. It does not address server identity
or timestamp conversion. Gachy now handles `cn_gf01`/`cn_qd01`, Mainland UID
fallbacks, and UTC+8 conversion independently of this script.

Do not use the `irm | iex` command as an implementation dependency. Even a pinned
revision executes third-party PowerShell in the user's session, while an unpinned
raw URL adds supply-chain mutability.
