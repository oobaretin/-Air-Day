# Cloud setup (future — not required for v1)

Air Day v1 runs **entirely on-device** and calls **Open-Meteo** directly. No Cloudflare Worker is required.

## When you might add push notifications

If you add remote alerts (e.g. “AQI crossed your rule while you’re away”), you would typically:

1. **APNs** — Apple Push Notification service certificate/key in Apple Developer.
2. **Minimal Cloudflare Worker** — Receives scheduled or webhook triggers, looks up device tokens (stored securely), sends APNs via HTTP/2 or a thin relay.
3. **Client** — Registers for push after opt-in on onboarding; stores rule preferences locally and syncs tokens to your backend only if you build account sync later.

### Stub Worker layout (not included in repo)

```
backend/
  wrangler.toml
  src/index.ts   # health + POST /register-device (stub)
```

Keep secrets in Wrangler secrets (`APNS_KEY`, etc.), never in the app binary.

## Open-Meteo

No API key. Respect [usage policy](https://open-meteo.com/en/terms); cache 30–60 minutes as the app already does.