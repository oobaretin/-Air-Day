# Air Day

One glance at whether today is a good time to run, walk, or exercise outside—using **weather** and **US air quality** at your location.

> **Disclaimer:** Air Day is for general information only. It is **not medical advice**. Always use your own judgment, especially if you have asthma or other health conditions.

## Stack

| Layer | Choice |
|--------|--------|
| UI | SwiftUI, iOS 17+ |
| Location | Core Location + reverse geocode (display name only) |
| Data | [Open-Meteo](https://open-meteo.com/) (no API key) |
| Logic | `AirDayCore` Swift package (unit tested) |
| Monetization | StoreKit 2 — `airday.pro.monthly`, `airday.pro.yearly` |
| Backend v1 | None (on-device + Open-Meteo). See [docs/CLOUD_SETUP.md](docs/CLOUD_SETUP.md) for future push. |
| Persistence | **SwiftData** — places, verdict history, alert rules; prefs + forecast cache in UserDefaults; widget via App Group `widgetSnapshot.v1` |

**Bundle ID:** `com.airday.app`

## Project layout

```
AirDayCore/          # Verdict thresholds, alert rules, shared App Group id
ios/
  AirDay.xcodeproj   # App + widget extension
  Configuration.storekit
  AirDay/            # SwiftUI app
  AirDayWidget/      # Lock Screen / small home widget (Pro data path)
docs/
  CLOUD_SETUP.md
```

## Before you have a paid Apple Developer account

You can still ship most of v1 on the **simulator**:

| Work | Account needed? |
|------|-----------------|
| Build & run on iOS Simulator | No |
| `AirDayCore` unit tests (`swift test`) | No |
| StoreKit local testing (`Configuration.storekit`) | No |
| Home screen / Lock Screen **widget on Simulator** | No (add widget from widget gallery) |
| TestFlight, App Store, on-device install with App Groups | Paid **Apple Developer Program** |

While you wait: use **Birthmate Run**, extend **AirDayCore**, test **Pro** purchases in the simulator, and capture **screenshots** for the App Store listing.

## Open in Xcode

1. Open `ios/AirDay.xcodeproj`.
2. Select your **Development Team** for targets **AirDay** and **AirDayWidget** (or use simulator only until enrollment is approved).
3. Enable **App Groups** capability (`group.com.airday.app`) on both targets if entitlements are not auto-managed.
4. In the Xcode toolbar, choose the run destination **Birthmate Run** (or any iOS 17+ simulator), then **⌘R**. The **AirDay** scheme references `Configuration.storekit` for subscription testing.

**Paywall shows “Loading plans…” forever or no price?**

1. Run the **AirDay** scheme (not AirDayWidget only).
2. **Product → Scheme → Edit Scheme… → Run → Options** → **StoreKit Configuration** = `Configuration.storekit`.
3. Stop the app, **⌘R** again (StoreKit config applies on launch).
4. On the paywall, tap **Retry** if needed. Local test prices are **$2.99/mo** and **$24.99/yr** from the StoreKit file (not App Store Connect until you’re enrolled).

**Stuck on “Launching…” / “Installing…” (activity badge shows 5+)?**

You likely pressed **Run** more than once. Do this:

1. **Product → Stop** (⌘.) — repeat until the stop button is inactive.
2. Run `./ios/scripts/stop-airday-builds.sh` (reboots Birthmate Run and kills stuck debuggers).
3. Wait **10 seconds**; close the activity dropdown in the status bar.
4. **⌘R once** only. Do not tap Run again while “Installing…” is showing.

If **Indexing | Paused** stays on, free disk space and use **Editor → Resume Indexing**.

**Several “Launching…” / “Building…” lines in Xcode?**

That’s normal for an app **with a widget**: Xcode builds **AirDay**, embeds **AirDayWidget**, and resolves **AirDayCore**—but only **one app** should open. Use scheme **AirDay** (not AirDayWidget alone). **Product → Scheme → Manage Schemes…** and **uncheck “Show”** for **AirDayCore** (Swift package) to reduce clutter. Stop duplicate runs: **⌘.** then avoid CLI `xcodebuild` while Xcode is building.

**Birthmate Run from Terminal:**

```bash
./ios/scripts/run-birthmate.sh
```

**Build failed: “database is locked”?**

Stop every build: **Product → Stop** (⌘.) in Xcode, quit other `xcodebuild`/scripts, wait ~5s, then **Clean Build Folder** and run again. Only one build should use `AirDay` DerivedData at a time.

**Indexing paused in Xcode?**

- Stop any stuck CLI build (`pkill -f 'xcodebuild.*AirDay'`) and don’t run `run-birthmate.sh` while Xcode is indexing.
- **Product → Clean Build Folder** (⇧⌘K), then **Editor → Restart Indexing** (or click *Indexing | Paused* in the status bar and resume).
- Free disk space if the drive is nearly full (Xcode pauses indexing below ~10–15 GB free). Dev caches alone usually aren’t enough—see **Freeing 15–20 GB** below.
- Quit Xcode, remove `~/Library/Developer/Xcode/DerivedData/AirDay-*`, reopen `ios/AirDay.xcodeproj`.

**Simulator feels slow on launch?**

- The **first** Xcode run compiles `AirDayCore` + both targets (often 1–3 minutes). Later runs are much faster.
- In Simulator menu: **Features → Location → Apple** (or Custom) so onboarding doesn’t wait on GPS.
- If “Launching…” hangs for many minutes: quit Simulator, then **Product → Clean Build Folder** (⇧⌘K) and run again.

### Regenerate Xcode project (optional)

If you add Swift files, run:

```bash
python3 ios/tools/generate_xcodeproj.py
```

The generator also patches **AirDay** and **AirDayWidget** scheme target IDs. Verify with:

```bash
./ios/scripts/verify-scheme-targets.sh
```

If Xcode still fails to build after regen, quit Xcode, run the script (must exit 0), then reopen the project.

## Open-Meteo examples

Replace `LAT` and `LON` with your coordinates (e.g. Austin: `30.27`, `-97.74`).

**Forecast (temp, precipitation, next hours):**

```http
GET https://api.open-meteo.com/v1/forecast?latitude=LAT&longitude=LON&current=temperature_2m,precipitation&hourly=temperature_2m,precipitation,precipitation_probability&forecast_hours=18&temperature_unit=celsius&precipitation_unit=mm&timezone=auto
```

**US air quality index:**

```http
GET https://air-quality-api.open-meteo.com/v1/air-quality?latitude=LAT&longitude=LON&current=us_aqi&hourly=us_aqi&forecast_hours=18&timezone=auto
```

The app merges these responses, caches results for **~45 minutes**, and supports pull-to-refresh.

## Verdict logic

`VerdictEngine` in **AirDayCore** combines US AQI, current temperature, and modeled rain over the **next 3 hours**. Sensitivity profiles adjust thresholds:

| Profile | Typical use |
|---------|-------------|
| **Runner** | Stricter on heat and rain |
| **Parent** | Balanced default |
| **Asthma** | Stricter on AQI |

Verdicts: **Go** · **Caution** · **Stay in**

## Tests

```bash
cd AirDayCore && swift test
```

## What’s next (release path)

Follow **[docs/RELEASE_CHECKLIST.md](docs/RELEASE_CHECKLIST.md)** — QA → screenshots → TestFlight → App Store.  
Listing copy: **[docs/APP_STORE_LISTING.md](docs/APP_STORE_LISTING.md)**.  
Before each upload: `chmod +x ios/scripts/pre-release.sh && ./ios/scripts/pre-release.sh`.

## TestFlight & App Store screenshots

When your Developer account is active, follow **[docs/TESTFLIGHT_AND_APP_STORE.md](docs/TESTFLIGHT_AND_APP_STORE.md)** for:

- Connect setup (App Group, subscriptions `airday.pro.monthly` / `airday.pro.yearly`)
- TestFlight internal/external QA checklist
- **Screenshot sizes** (6.7″ Pro Max), recommended 6–8 frames, and capture commands

**Shot-by-shot:** [docs/SCREENSHOT_PLAYBOOK.md](docs/SCREENSHOT_PLAYBOOK.md).  
Save PNGs to `docs/screenshots/` via **⌘S** or:

```bash
./ios/scripts/capture-app-store-screenshot.sh 01-today-go.png
```

## Manual QA (simulator)

1. **Onboarding** — profile → location → land on Today with forecast.
2. **Today** — pull to refresh; error banner + Retry if airplane mode; tap **sensitivity** chip; **best time** card when hours look good.
3. **Places** — add/select place (free: 1 place); jumps to Today.
4. **Settings** — sensitivity; Pro: alert rules + weekly summary; legal text.
5. **Paywall** — purchase/restore with StoreKit config; 5 places + Pro widget details.
6. **Widget** — run app once, add **Air Day** widget; free shows verdict only, Pro shows AQI/temp/best time. After pull-to-refresh on Today, the widget reloads from App Group payload `widgetSnapshot.v1` (see `AirDayCore/WidgetSnapshot.swift`).

## Free vs Pro

| Feature | Free | Pro |
|---------|------|-----|
| Saved places (GPS **or** US ZIP) | 1 | Up to 5 |
| Daily verdict & forecast | Yes | Yes |
| Best-time window (Today) | Yes | Yes |
| Widget | Verdict + place name | + AQI, temp, best window |
| Custom alert rules | — | Yes |
| Weekly summary (7-day log) | — | Yes |

## Freeing 15–20 GB (macOS)

You currently need **~7 GB more free** on top of today’s **~8 GB** to hit **15–20 GB** comfortable for Xcode. Air Day’s workspace caches are small; most space is elsewhere on the Mac.

**Fast wins (Apple UI)** — ** → System Settings → General → Storage**:

1. **Empty Trash** (often several GB).
2. **Downloads** — remove old installers (`.dmg`, `.zip`).
3. **Applications** — delete unused apps.
4. **Documents / Large Files** — review biggest items.
5. **iOS Files** or **Device backups** if shown.

**Developer cleanup (Terminal)** — run only when Xcode is quit:

```bash
# DerivedData (safe; rebuilds on next compile) — often hundreds of MB to a few GB
rm -rf ~/Library/Developer/Xcode/DerivedData/*

# Simulator caches + dead simulators — can free ~1–3 GB
rm -rf ~/Library/Developer/CoreSimulator/Caches/*
xcrun simctl delete unavailable

# Optional: wipe app data on ALL simulators (keeps iOS runtime; Birthmate Run resets)
# xcrun simctl erase all
```

**Do not remove** your only **iOS 18.0** simulator runtime (~7.8 GB) unless you plan to re-download it.

This repo’s helper (workspace caches only):

```bash
chmod +x scripts/free-disk-space.sh
./scripts/free-disk-space.sh
```

After freeing space, reopen Xcode → **Editor → Restart Indexing**.

## Privacy

Location is used to request Open-Meteo data for your coordinates. Preferences and cache stay on device unless you add a backend later.