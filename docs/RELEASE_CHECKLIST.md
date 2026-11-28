# Release checklist — you are here

Product and v2 UX are in place. Use this as the **order of operations** before public App Store release.

---

## Now (no paid Developer account)

- [ ] Run **Manual QA** — [README](../README.md#manual-qa-simulator)
- [ ] `cd AirDayCore && swift test` and `./ios/scripts/pre-release.sh` (when on a Mac with Xcode)
- [ ] Capture **6–8 screenshots** — [SCREENSHOT_PLAYBOOK.md](SCREENSHOT_PLAYBOOK.md) (step-by-step); sizes in [TESTFLIGHT § B](TESTFLIGHT_AND_APP_STORE.md#part-b--app-store-screenshots)
- [ ] Update **[PRIVACY_POLICY.md](PRIVACY_POLICY.md)** contact email/name
- [ ] Draft Connect copy — [APP_STORE_LISTING.md](APP_STORE_LISTING.md)

---

## When Developer Program is approved

- [ ] Xcode: **Team** on **AirDay** + **AirDayWidget**; **App Groups** `group.com.airday.app` on both
- [ ] App Store Connect: app record + subscriptions (`airday.pro.monthly`, `airday.pro.yearly`)
- [ ] Agreements, tax, banking (IAP won’t work until done)
- [ ] **Archive** → Upload → **TestFlight** internal — full [Part A](TESTFLIGHT_AND_APP_STORE.md#part-a--testflight-checklist)
- [ ] On-device TestFlight QA (purchase, widget, alerts, restore)
- [ ] External TestFlight (optional) → App Review for beta

---

## App Store submission

- [ ] Screenshots + metadata from [APP_STORE_LISTING.md](APP_STORE_LISTING.md)
- [ ] Privacy Policy URL live
- [ ] App Privacy questionnaire matches [PRIVACY_POLICY.md](PRIVACY_POLICY.md)
- [ ] Submit for review; respond to review questions using listing **Review notes**

---

## After 1.0 ships

| Idea | Notes |
|------|--------|
| Supabase / sync | [CLOUD_SETUP.md](CLOUD_SETUP.md) |
| Forecast cache in SwiftData | Optional; UserDefaults OK for v1 |
| GitHub Actions | `.github/workflows/ci.yml` runs on push |
| Localization | EN first; add `Localizable.strings` later |

---

## Version bump for each TestFlight upload

1. Increment **`CFBundleVersion`** in `ios/AirDay/Resources/Info.plist` (and widget if you version it separately).
2. Archive again; same **`CFBundleShortVersionString`** until you ship a new marketing version (e.g. 1.0 → 1.1).