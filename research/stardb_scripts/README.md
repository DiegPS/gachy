# StarDB script snapshots

Downloaded on 2026-09-12 for static comparison only. These files are untrusted
third-party PowerShell and must not be executed. They were downloaded as text;
none of them was piped to `iex` or otherwise run.

| File | Source | Bytes | SHA-256 |
|---|---|---:|---|
| `genshin_global.ps1` | `https://stardb.gg/wish` | 3,856 | `89E6A736845AC0253152C49D449DDED922FB7E738EE2F760E6FC21D175837B29` |
| `genshin_cn.ps1` | `https://stardb.gg/wish_cn` | 3,859 | `D12C33C09EFDF329BAD5C29CC8788A594768124CF66ABE0CDF03BE13200618B2` |
| `star_rail_global.ps1` | `https://stardb.gg/warp` | 4,466 | `06625C9C7BBCBE6EB3522B5969C8523D126775A62C60C21930331B5ABCF143F5` |
| `star_rail_cn.ps1` | `https://stardb.gg/warp_cn` | 4,463 | `3EA5D66F5386E48BE828832664131552516B2E1FE945A3BA24B7B7E8C1C1D50D` |
| `zzz_global.ps1` | `https://stardb.gg/signal` | 4,090 | `46D5DBABB0965E69CC1A7077DF0B44D0F3711C260DDE6891D2CDA3D0BFED00BF` |
| `zzz_cn.ps1` | `https://stardb.gg/signal_cn` | 4,120 | `A3A712046B2BD294BD4834A268B13C2CE2D895BB1DC867ABD9DE811B13B4B4CC` |

Static inspection found no request to a StarDB ingestion endpoint. Each snapshot
reads local HoYoverse cache data, validates a candidate URL against the URL it
extracted, and copies the credential-bearing URL to the clipboard. This finding
only applies to the hashes above; the short URLs can serve different content in
the future.
