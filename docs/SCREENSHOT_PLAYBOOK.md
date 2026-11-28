# App Store screenshot playbook — Air Day

**Target device:** iPhone **15 Pro Max** or **16 Pro Max** (portrait **1290 × 2796**).  
**Output folder:** `docs/screenshots/` (PNGs are gitignored; keep masters there).

Before you start:

1. **Scheme:** AirDay → Edit Scheme → Run → Options → **StoreKit Configuration** = `Configuration.storekit`.
2. **Regenerate project** if you added files recently: `python3 ios/tools/generate_xcodeproj.py`
3. **Light mode:** Settings → Display → Light (or Simulator appearance Light).
4. **Dynamic Type:** Default (not Accessibility sizes) unless you want an accessibility marketing frame.

---

## Simulator setup (once per session)

| Step | Action |
|------|--------|
| 1 | Xcode → destination **iPhone 16 Pro Max** (or 15 Pro Max) → **⌘R** |
| 2 | Simulator → **Features → Location → Custom Location…** → **30.2672, -97.7431** (Austin, TX) — usually yields readable AQI + weather |
| 3 | Complete **onboarding** if needed (Runner profile, notifications optional) |
| 4 | **Today** → pull to refresh → wait for **Go** / **Caution** hero with real temp (not `—`) |
| 5 | (Optional) Simulator → **View** → toggle status bar clean: **Features → Hide Bezels** for marketing; avoid showing “Debug” overlays |

Capture command after each frame is ready:

```bash
./ios/scripts/capture-app-store-screenshot.sh 01-today-go.png
```

Or **File → Save Screen** (⌘S) in Simulator.

---

## Required minimum (3 frames)

Ship at least **Today**, **Places or verdict detail**, and **value prop** (onboarding or paywall).

| File name | Screen | How to get there |
|-----------|--------|------------------|
| `01-today-go.png` | **Today** | Tab **Today**; ensure verdict + AQI + temp visible after refresh |
| `02-verdict-detail.png` | **Verdict factors** | Tap verdict hero → “Why this verdict?” navigation (not empty reasons) |
| `03-places.png` | **Places** | Tab **Places**; at least one place row with checkmark |

---

## Full set (8 frames — recommended order)

Do these in order so **Pro** and **widget** data exist before later shots.

### 1 — `01-today-go.png` — Today

- **Tab:** Today  
- **Show:** Location line, **Go** (or Caution) hero, metrics grid, optional **best time** card  
- **Avoid:** Error banner, loading skeleton, stale “May be outdated” if you can refresh first  
- **Caption (overlay optional):** “One glance before you go outside”

### 2 — `02-verdict-detail.png` — Why this verdict

- From Today, **tap** the verdict card  
- **Show:** Expanded hero + **What went into this call** list  
- **Back** afterward (don’t screenshot with nav back button mid-animation)

### 3 — `03-places.png` — Places

- **Tab:** Places  
- **Free:** one place is fine  
- **Pro (for marketing):** complete StoreKit **purchase** in sim first, add 2–3 ZIPs (e.g. `78701`, `10001`, `90210`) so the list looks full  
- **Show:** Checkmark on active place, header count `1/1` or `3/5`

**Pro unlock in Simulator (no paid account):**

1. Settings → **Upgrade to Pro** → subscribe with StoreKit test ($2.99 / $24.99).  
2. Dismiss paywall; confirm Settings shows **Air Day Pro**.

### 4 — `04-onboarding.png` — Onboarding

- **Settings** → **Reset onboarding** (DEBUG section) **or** delete app and reinstall  
- **Show:** Page **1** (“Know before you go”) or page **2** profile picker (three cards)  
- **Do not** include DEBUG buttons in frame if possible (screenshot page 1 avoids Austin demo link on page 3)

### 5 — `05-settings-pro.png` — Settings hub

- Finish onboarding again if you reset (use Austin custom location).  
- **Tab:** Settings  
- **Show:** **Air Day Pro** plan card + bottom **Customize alert rules** (Pro) or **Upgrade to Pro** (Free — use for free-tier listing variant)

### 6 — `06-paywall.png` — Pro paywall

- Settings → **Upgrade to Pro** (or Places limit)  
- **Wait** until yearly price appears (not redacted placeholders forever)  
- **Show:** Feature bullets + bottom **Start** yearly CTA with price  
- **Avoid:** “Prices unavailable” / endless Retry

### 7 — `07-widget-home.png` — Home screen widget

1. Today → pull to refresh (updates `widgetSnapshot.v1`).  
2. Home screen → long-press → **Edit Home Screen** → **+** → search **Air Day** → add **small** widget.  
3. **Show:** Verdict + place name; **Pro** adds AQI/temp/best time.  
4. Screenshot **home screen** with widget (⌘S). Save as `07-widget-home.png`.

### 8 — `08-weekly-summary.png` — Weekly summary (Pro)

- Requires **Pro** and several **Today** refreshes over multiple calendar days **or** use what you have after a few refreshes same day (may show 1 day — still OK).  
- Settings → Pro features → **Weekly summary**  
- **Show:** Last 7 days counts (Go / Caution / Stay in)

**Lock Screen alternative (swap for #7 or add):**

- Lock Screen → Customize → add **Air Day** rectangular widget → screenshot lock screen → `07b-widget-lock.png`.

---

## Two listing variants

| Variant | Frames to swap |
|---------|----------------|
| **Free-focused** | `05` shows **Upgrade**; `03` shows **1/1** places; widget `07` shows “Open Air Day for full details” |
| **Pro-focused** | After StoreKit purchase: `03` **3/5** places, `07` with AQI/temp, include `06` + `08` |

You can upload **one** set; Pro frames sell upgrades.

---

## Quality checklist (before upload)

- [ ] Resolution **1290 × 2796** (check with Preview → Tools → Adjust Size)  
- [ ] No personal email/debug text  
- [ ] Status bar: full battery or hide with marketing overlays (optional)  
- [ ] Same **light** theme across all frames  
- [ ] No placeholder redacted paywall cards in `06`

---

## Upload in App Store Connect

1. **App Store** → your app → **Screenshots** → **6.7" Display**  
2. Drag `01` … `08` in story order (Today first).  
3. Optional: add **caption** text in design tool (Figma/Canva) — Apple does not use filenames.

---

## Troubleshooting

| Problem | Fix |
|---------|-----|
| Temp shows **—** | Pull to refresh; ensure latest build (Open-Meteo `temperature_2m` decode) |
| Paywall empty | AirDay scheme + `Configuration.storekit`; relaunch app |
| Widget stale | Open app, refresh Today, wait 30s, edit widget |
| Onboarding won’t show | Delete app or Settings → Reset onboarding (debug) |
| Wrong resolution | Destination must be **Pro Max**, not SE or iPad |

See also [TESTFLIGHT_AND_APP_STORE.md](TESTFLIGHT_AND_APP_STORE.md) Part B and [APP_STORE_LISTING.md](APP_STORE_LISTING.md).