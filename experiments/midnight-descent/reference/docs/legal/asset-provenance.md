# Asset provenance and licensing

The repository remains publicly readable. The [proprietary project license](../../LICENSE) reserves rights in protected project-owned material, and the [community content policy](COMMUNITY-CONTENT.md) permits defined gameplay and fan content. Neither overrides applicable third-party licenses. This provenance document grants no separate rights.

| Material | Source / evidence |
| --- | --- |
| Album artwork and crop hashes | [CollectionArt](../../src/BlackjackCasino.Assets/CollectionArt/manifest.json) |
| Lobby hero parallax plates | [Artwork source and composition notes](../../src/BlackjackCasino.Assets/LobbyHero/README.md) |
| Empire room illustrations | [Original art and prompt notes](../../src/BlackjackCasino.Assets/Empire/README.md) |
| Shop portrait artwork | [Portrait sources](../../src/BlackjackCasino.Assets/Portraits/README.md) |
| Nine Lives art | [Original symbol artwork](../../src/BlackjackCasino.Assets/NineLives/README.md) |
| Synthesized music and soundfont | [Music notes](../../src/BlackjackCasino.Assets/Music/README.md), [GeneralUser GS license](../../src/BlackjackCasino.Assets/Music/GeneralUser-GS-license.txt) |
| Midnight Valley UI | [Pixemith original asset manifest](../../src/BlackjackCasino.Assets/Valley/Pixemith/manifest.json), [CC0 license included in upload](../../src/BlackjackCasino.Assets/Valley/Pixemith/LICENSE.txt), [original source](https://arslaneren-dev.itch.io/free-pixel-ui-pack) |
| Imported soundtracks | [Track inventory and source licenses](../../src/BlackjackCasino.Assets/Music/Licensed/README.md) |
| Godot and included fonts | [Godot license](../../games/shared/licenses/GODOT-LICENSE.txt), [copyright](../../games/shared/licenses/GODOT-COPYRIGHT.txt), [Alegreya Sans](../../games/midnight-descent/fonts/OFL-AlegreyaSans.txt), [Cinzel](../../games/midnight-descent/fonts/OFL-Cinzel.txt) |

## Central release notices

- [Asset registry](../../frontend/src/lobby/asset-licenses.json): known external media, attribution, source and modification records, plus project-owner provenance and permission declarations.
- [Third-party notices](THIRD-PARTY-NOTICES.txt): shipped at package root; the registry and full font/SoundFont licenses are shipped under Licenses/.
- Lobby Settings > Credits & licenses displays the same media registry offline. Existing per-mode credits and source manifests remain intact.
- The frontend build generates ModernFrontend/licenses/frontend-dependencies.txt from installed lockfile production dependencies and original license files, failing if a license is missing. Native package verification checks notice presence and source hashes.

All four imported soundtracks match the documented CC0 source recordings. The [audio comparison report](audio-comparison.json) records two exact SHA-256 matches and two full-length acoustic matches. Release validation binds the verified SHA-256 values to the packaged MP3s. The archive and source evidence of Gambit, Hotline and Valley remain authoritative for individual source files. Native Windows runtime and WebView2 SDK notices are now collected from the actual publish inputs; see [native runtime licensing](native-runtime-licensing.md). Final release review still needs to address Microsoft distribution terms, platform disclosure requirements and any independently identified third-party rights or provenance exceptions. No license for the game itself is granted or changed here.

## Project-owner provenance declaration — 2026-12-08

The recorded origin of the previously unresolved project-generated graphics in Collection / album, Jigsaw Puzzle, Chill Lounge, older lobby artwork, Tower Defense, Midnight Manor 3D and Midnight Descent is ChatGPT (OpenAI), based on the dated project-owner provenance declaration. The declaration applies to the project's own generated graphics at snapshot `428e434a5d181a58125d84fcd0cc4d89da24ac08`. It does not override documented external assets or imply that imported files, fonts, software, music or third-party components were AI-generated. The asset registry records this as an owner declaration, not independently verified per-file generation metadata. Review applicable AI disclosure requirements and third-party rights before commercial release. No claim of copyright exclusivity or new public license is made.

The two ASTER Hotline photographs `frontend/src/hotline/assets/yuki.webp` and `frontend/src/hotline/assets/sora.webp` are photographs taken with the project owner's phone, with commercial use in The Midnight Club expressly permitted by the dated photographer declaration. No separate redistribution license for the original photos is granted. Personal identifying metadata is not added to the register.

The Gambit story-art archive records supply exact original source URLs for the three Ansimuz collections, Atari Boy's Gipsy merchant sprites and kiddolink's NPC pack; these are now mirrored in the central register. The existing per-file archive and transformation evidence remains authoritative.

## Asset registry review (2026-12-08)

The repository snapshot `7b4065a1c5ff9168c55b843d7d175f01c1789051` contains 809 tracked media files. The central registry contains 31 external asset or production-tool source entries, with concrete source-file patterns and links to the original source records. Required CC BY notices, OFL files, retained Gambit/Valley license and credit records and soundtrack checksums are validated by the release tools. The repository contract verifies registry consistency, presence of the source patterns, and the four audio evidence records. The review covers the current tracked asset inventory and documented provenance, not a fresh independent legal or visual similarity assessment of every file. Project-generated graphics rely on the recorded provenance declaration; platform AI disclosure and third-party rights review remain separate release requirements. GeneralUser GS's sample-provenance caveat remains documented in the shipped license. No new public license for the game or its own artwork is granted.
