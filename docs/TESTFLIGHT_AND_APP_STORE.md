# TestFlight & App Store — Air Day checklist

Use this when your **Apple Developer Program** membership is active. Until then, use the [Manual QA](../README.md#manual-qa-simulator) section and capture **simulator** screenshots for drafts (same layouts; upload **device-resolution** captures after enroll).

**Bundle ID:** `com.airday.app`  
**App Group:** `group.com.airday.app`  
**Subscriptions:** `airday.pro.monthly`, `airday.pro.yearly` (subscription group **Air Day Pro**)

---

## Part A — TestFlight checklist

### A1. Apple Developer & identifiers

- [ ] Enrolled in [Apple Developer Program](https://developer.apple.com/programs/) (team in Xcode: **AirDay** + **AirDayWidget** → Signing & Capabilities).
- [ ] App ID `com.airday.app` registered; **App Groups** enabled and linked to `group.com.airday.app`.
- [ ] Widget extension App ID registered with the **same** App Group (matches `AirDayWidget.entitlements`).
- [ ] Certificates: **Apple Distribution** for App Store (Xcode can manage automatically).

### A2. App Store Connect app record

- [ ] [App Store Connect](https://appstoreconnect.apple.com/) → **Apps** → **+** → New App.
- [ ] Platform **iOS**, name **Air Day**, bundle `com.airday.app`, SKU (e.g. `airday-ios-001`).
- [ ] Primary language **English (U.S.)**, category **Weather** or **Health & Fitness** (pick one story and keep metadata consistent).

### A3. Subscriptions (required before real IAP on TestFlight)

- [ ] **Monetization → Subscriptions** → create group **Air Day Pro** (match `Configuration.storekit`).
- [ ] Add products with **exact** IDs:
  - `airday.pro.monthly`
  - `airday.pro.yearly`
- [ ] Localization: display name, description, review screenshot for subscriptions if Apple requests it.
- [ ] Subscription **review notes**: “Pro unlocks up to 5 places, custom AQI alert rules, weekly summary, and detailed widget fields.”
- [ ] Paid Applications Agreement and tax/banking complete in App Store Connect (or IAP will not work).

### A4. Capabilities & privacy (Connect + Xcode)

| Topic | Air Day |
|--------|---------|
| Location | **When In Use** — copy matches `NSLocationWhenInUseUsageDescription` in Info.plist |
| Notifications | Local only (no push cert required for v1); user opts in during onboarding |
| App Group | Required for widget; must match on app + widget targets |
| Data collection | Forecast/location sent to **Open-Meteo** only; preferences on device |

- [ ] **App Privacy** questionnaire: location used for **app functionality**; data not used for tracking; link to in-app Privacy text.
- [ ] **Export compliance**: typically **No** for proprietary encryption only (standard HTTPS); confirm in upload dialog.

### A5. Build & upload

- [ ] Xcode: **Any iOS Device (arm64)** or generic iOS device — **not** simulator.
- [ ] Scheme **AirDay** (embeds widget). Version **1.0 (1)** or bump `CFBundleVersion` for each upload.
- [ ] **Product → Archive** → **Distribute App** → App Store Connect → Upload.
- [ ] Wait for processing (email or Connect **TestFlight** tab).

### A6. TestFlight testing

**Internal (up to 100 team members, no review):**

- [ ] Add yourself under **Users and Access** → enable TestFlight.
- [ ] Install via **TestFlight** app; grant **location** and (optional) notifications.

**External (wider testers, requires Beta App Review):**

- [ ] Test **What to Test** blurb written.
- [ ] **Beta App Review** submitted with contact info.
- [ ] Tester installs build; verify **not** using StoreKit file (real App Store products).

### A7. On-device TestFlight QA (copy/paste)

Run this once per build:

1. [ ] Fresh install → **onboarding** → Today shows forecast.
2. [ ] **Places** — add GPS place; free tier blocks second place and opens paywall.
3. [ ] **Purchase** monthly or yearly (sandbox or production per Apple’s current TestFlight rules).
4. [ ] **Pro** — second place, **alert rules**, **weekly summary**, widget shows AQI/temp/best time.
5. [ ] **Restore purchases** on a second device or after reinstall.
6. [ ] **Widget** — add home + Lock Screen; pull to refresh on Today; widget updates within ~1 minute.
7. [ ] Airplane mode → error banner → **Retry**.
8. [ ] **Settings** → legal screens readable.

### A8. Common upload blockers

| Symptom | Fix |
|---------|-----|
| Missing compliance | Answer export / encryption in organizer or Connect |
| Invalid entitlements | App Group on **both** targets; regenerate provisioning profiles |
| No products on device | Create subscriptions in Connect; wait for **Ready to Submit** |
| Widget empty | Open app once, refresh Today; check App Group on physical device |
| Archive fails signing | Set **Development Team** on AirDay + AirDayWidget |

---

## Part B — App Store screenshots

Apple accepts PNG or JPEG **without transparency**, **sRGB**, portrait for iPhone.

### B1. Required sizes (2025 — iPhone-only app)

Provide at least **one** set for the **largest** phone you support. Easiest path:

| Display | Simulator device | Pixel size (portrait) |
|---------|------------------|------------------------|
| **6.9"** (if listed) | iPhone 16 Pro Max | 1320 × 2868 |
| **6.7"** | iPhone 15 Pro Max / 14 Pro Max | **1290 × 2796** |
| **6.5"** (if Connect still asks) | iPhone 11 Pro Max | 1284 × 2778 |

**Recommendation:** Capture on **iPhone 16 Pro Max** (or 15 Pro Max) simulator at **100% scale** — often satisfies Connect with one upload.

Upload in Connect → **App Store** tab → **Screenshots** (per localization).

### B2. Suggested shot list (6–8 frames)

Prepare **real data** (not redacted loaders). Use **Features → Location → Custom** (e.g. Austin `30.27, -97.74`) for a clean **Go** or **Caution** day.

| # | Screen | What to show | Caption idea (marketing) |
|---|--------|----------------|-------------------------|
| 1 | **Today — Go** | Verdict hero, AQI, temp, precip, best time | “One glance: is it a good day outside?” |
| 2 | **Today — detail** | Tap hero → verdict factors | “See why — weather and US AQI” |
| 3 | **Places** | 2–3 saved places (Pro) or 1 (Free) | “Home, work, and your trail” |
| 4 | **Onboarding** | Page 1 or profile picker | “Built for runners, parents, and asthma sensitivity” |
| 5 | **Settings → Pro** | Plan card + bottom CTA | “Go Pro: more places and alerts” |
| 6 | **Paywall** | Prices loaded (device/Connect, not empty Retry) | “Unlock 5 places and smart alerts” |
| 7 | **Widget** | Small + Lock Screen rectangular | “Verdict on your Lock Screen” |
| 8 | **Weekly summary** (Pro) | Go / Caution / Stay in counts | “Your week at a glance” |

Skip frames you don’t need; Apple allows **3–10** screenshots per size.

### B3. Capture in Simulator

1. Xcode → run **AirDay** on **iPhone 15 Pro Max** (or 16 Pro Max).
2. **Features → Location → Custom Location…** (set coordinates).
3. Navigate to each screen; hide status clutter if desired (**Settings → Developer → Status Bar** overrides in Simulator).
4. **File → Save Screen** (⌘S) or Terminal:

```bash
# After booting the screenshot simulator:
xcrun simctl io booted screenshot ~/Desktop/airday-01-today.png
```

5. Store masters in `docs/screenshots/` (optional; folder is gitignored or commit only finals you ship).

Helper (from repo root):

```bash
./ios/scripts/capture-app-store-screenshot.sh today.png
```

### B4. Visual quality bar

- [ ] **Dynamic Type** at default or Large — titles not clipped.
- [ ] **Dark vs Light:** pick one theme per set (Light matches playful teal cards).
- [ ] No **“Prices unavailable”** or debug **Reset onboarding** in frames.
- [ ] Show **disclaimer** only if it’s a trust frame; not on every shot.
- [ ] Lock Screen widget: add widget in gallery **while simulator is running** the app with fresh `widgetSnapshot.v1`.

### B5. App Store metadata (same submission)

- [ ] **Subtitle** (30 chars): e.g. `Outdoor air & weather verdict`
- [ ] **Keywords**: air quality, AQI, run, walk, outdoor, weather, pollen-adjacent terms (no competitor names).
- [ ] **Description**: lead with problem → Go/Caution/Stay in → Pro bullets → Open-Meteo attribution → **not medical advice**.
- [ ] **Support URL** and **Privacy Policy URL** — start from [PRIVACY_POLICY.md](PRIVACY_POLICY.md) (host raw GitHub, Pages, or your domain).
- [ ] **Age rating**: 4+ typical; no medical diagnosis claims.
- [ ] **Review notes** for Apple: test account not required (no login); explain location + Open-Meteo; how to reach paywall (Settings → Upgrade).

---

## Part C — Versioning for each upload

| Field | Where | Practice |
|-------|--------|----------|
| **Marketing version** | `CFBundleShortVersionString` | `1.0`, `1.1` for user-visible releases |
| **Build number** | `CFBundleVersion` | Increment **every** TestFlight upload (`1`, `2`, `3`…) |

After editing `ios/AirDay/Resources/Info.plist`, rebuild and archive.

---

## Quick links

- [App Store Connect](https://appstoreconnect.apple.com/)
- [TestFlight overview](https://developer.apple.com/testflight/)
- [Screenshot specifications](https://developer.apple.com/help/app-store-connect/reference/screenshot-specifications/)
- [In-app purchase setup](https://developer.apple.com/help/app-store-connect/configure-in-app-purchase-settings/)