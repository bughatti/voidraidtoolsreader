# VoidRaidToolsReader Changelog

## [1.1.0] — 2027-01-01

- **One look everywhere:** the consent dialog has the rounded navy Void look now.

## [1.0.20] — 2026-12-30

- **Resize any Void box: hold Ctrl + Alt and roll the mouse wheel over it.** It keeps its size and its spot after a reload; the plain wheel stays the camera's.
- Thin borders and rounded edges no longer get cut off or vanish at some screen sizes, and every Void window has the same rounded Void look.
- Void hub window: cleaner Dungeons and Quest Book pages, boss chips never overlap, closed raids are left out of For you now.
- Void minimap button: each addon is listed once, named by what's inside it, and the list of Void addons says which addon each merged one lives in now.

## [1.0.19] — 2026-11-12

- **Fixed: a side of a box could be missing**, e.g. the right line of the recipes box and its buttons when the game window is an odd number of pixels wide. Every Void box now always shows all four border lines.

## [1.0.18] — 2026-11-12

- **The permission box can be dragged and stays where you put it**, even after a restart.
- **Void hub button:** left-click opens one panel with all your Void addons by name, grouped, each with its own on/off switches (it replaces the ring of icons), with a background slider. The hub's info window now stays where you put it.

## [1.0.17] — 2026-11-09

- **Fixed: box borders missing a side.** Depending on where a window sat on screen, its left, right or bottom line could vanish. Borders are now exactly one screen pixel and can't round away.

## [1.0.16] — 2026-11-03

### Changed
- Clearer wording in the upload consent window and the README. No change to what is recorded or uploaded.

## [1.0.15] — 2026-11-02

### Changed
- **Void hub:** right-click it for **Copy settings from...**: take another character's settings for your Void addons.

### Fixed
- **Void hub:** its position on your minimap is saved per character again, like in the other Void addons.

## [1.0.14] — 2026-11-02

### Changed
- **Void hub icon:** your Void addons now pop out in rings around the hub icon, fanning away from the minimap, instead of one long column. The pop-up also works while another addon moves or fades the minimap.

## [1.0.13] — 2026-11-01

### Changed
- **Void hub icon:** the list of Void addons is up to date (adds VoidGather and VoidSweep, refreshed descriptions).

## [1.0.12] — 2026-11-01

### Fixed
- **"No player named … is currently playing" in chat.** The addon sent itself a hidden message by your bare character name; when another character with the same name exists on a different realm, the game tried that one instead and printed the error. That message wasn't used any more, so it's gone.

## [1.0.11] — 2026-10-31

### Fixed
- A fight cut short by a boss pull, a logout or a /reload is now saved and uploaded (it was kept with no end time and skipped).
- No longer closes the tooltip you're reading when an enemy starts casting.
- Friendly casts are ignored.
- `/vrtr` (and the minimap button) always opens the upload settings, so you can change your choice later.

## [1.0.10] — 2026-10-15

### Changed
- **Records less.** In the open world it now records only fights with **rares and world bosses** (it used to record every fight anywhere). Raids, dungeons and delves are unchanged.
- Turned off old research logging that recorded game events, system messages and every played sound into your saved data — none of it was used. Your saved file gets smaller.
- The privacy section now spells out exactly when it records.

## [1.0.9] — 2026-10-14

### Changed
- Updated for WoW 12.1.5 — no longer shows as out of date.

## [1.0.8] — 2026-10-06

### Changed
- The Void addons info panel (`/vhub info`) now lists only the addons you can actually get, with up-to-date descriptions.

## [1.0.7] — 2026-08-11

### Fixed
- **Patch 12.1 taint crashes:** the `UNIT_AURA` handler threw secret-value errors
  in instances — first a boolean test on secret `isFullUpdate`
  (`SessionRecorder.lua:562`), then `ipairs` on the now-secret `addedAuras` table
  (`:577`). All secret-prone aura data (`isFullUpdate`, the `addedAuras` list, and
  per-aura `isHarmful`/`spellId`) is now guarded with `issecretvalue`; the raw
  UNIT_AURA capture path is skipped when the payload is secret (instanced aura
  data still comes from the periodic probe / ETEA), so no more Lua error spam.

### Changed
- Compatibility with patch 12.1 "Curse of Ula'tek" (TOC interface bump to 12.1).

## 1.0.6 — 2026-06-22

### Changed
- Quieter login — removed the leftover "poly detector armed" startup line.

## 1.0.5 — 2026-06-22

### Changed
- Quieter startup — removed the load-banner chat messages that printed on login.

## 1.0.4 — 2026-06-20

### Compatibility
- Updated for WoW **12.0.7** (Sporefall). Verified every C_* API call against the patched client — all present; no code changes needed.

## 1.0.3 — 2026-06-10

### Changed
- **Consent dialog now spells out the uploader requirement.** Previously the dialog said "Allow uploads will upload sessions to voidscout.io" which made it sound like clicking the button was sufficient. In reality the Lua sandbox prohibits addons from making HTTP requests directly, so a separate background daemon (`voidscout-uploader.exe`) has to be installed for data to actually leave the machine. The dialog now includes a "STEP 2 — you also need the uploader" section with a copyable GitHub Releases URL.
- `CONSENT_VERSION` bumped 1 → 2 so existing users see the updated dialog once on next login.
- `/vrtr` slash now also prints the uploader URL when consent is "allowed", in case the user forgot or the daemon got killed.

## 1.0.2 — 2026-06-10

### Fixed
- **First-session crash**: `SessionRecorder.generateUUID()` called `math.randomseed`, which Blizzard removed from the WoW Lua sandbox in 12.0.5. The session's first event push crashed with `attempt to call a nil value`, blocking the entire Reader from recording. `math.random` is already pre-seeded — the seed call was both unnecessary and fatal.
- **Script-time-limit watchdog crashes mid-raid**: 14 ring-buffer sites across `SessionRecorder.lua`, `Core.lua`, and `IdentityProbes.lua` used the naive `while #t > cap do table.remove(t, 1) end` pattern. `table.remove(t, 1)` shifts every element — so once a buffer crossed its cap, every subsequent event triggered a full-array shift. In a 20-man raid (~50+ events/sec) the watchdog fired within a minute and dumped errors like `"Script has exceeded its execution time limit"` (we saw counts of 48-67). All sites replaced with a single O(n) bulk drop of the oldest 10% — next 10% of appends are then free, amortizing the cost.

### Internal
- Added `_capLog(t, cap)` helper in `Core.lua` (exported as `VoidRaidToolsReader_capLog`); mirrored in `IdentityProbes.lua` so each file is self-contained.

## 1.0.1 — 2026-06-09

### Added
- First-run consent dialog explaining what gets uploaded and offering an "Allow uploads" / "Local-only" choice. Persists in `VoidRaidToolsReaderDB.consent`.
- `/vrtr` slash for consent state + opt-out: `/vrtr optout` (local-only), `/vrtr optin` (allow uploads), `/vrtr` (show current state, open dialog if undecided).
- `VRTReader_IsUploadAllowed()` public predicate that `SessionRecorder.queueForUpload` checks before pushing to `pending_uploads`. Local-only mode still records sessions to disk for `/vrtsr` inspection, just doesn't queue for upload.
- `PLAYER_LOGIN` backfill drainer in `SessionRecorder`: any stored session that finished but never hit the upload queue (logout/disband/reload mid-fight skipped `endSession`) gets pushed in now, deduped by `session_id`.
- README documenting exactly what's collected, what isn't, and the TOS posture (the same kind of data your own combat log records).

## 1.0.0 — 2026-06

First release. Silent session recorder for VoidRaidTools. Captures per-encounter ETEA events + friendly aura applications + group composition to `VoidRaidToolsReaderDB`. Go uploader at `voidscout-uploader/` drains the queue to `api.voidscout.io`.
