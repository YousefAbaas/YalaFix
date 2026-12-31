<div align="center">

<img src="public/assets/images/logo.png" alt="YalaFix logo" height="120">

# YalaFix

**An AI-assisted home-maintenance app: diagnose a fault, get a technical report, and book a verified technician.**

React · TypeScript · Vite · Tailwind CSS · Arabic + English (RTL/LTR, automatic)

</div>

---

## Overview

YalaFix guides customers from describing a home maintenance problem to booking a verified technician:

1. **Describe the problem** in the smart assistant chat, which classifies the fault as *simple*, *complex*, or *danger*.
2. **Simple faults** receive step-by-step self-repair instructions. **Complex or dangerous faults** receive safety precautions and recommendations to call a professional or emergency civil defense (configurable via `VITE_EMERGENCY_NUMBER`, default `113`).
3. **Generate a technical report** with skeleton loading and send it attached to the best-matching nearby technician.
4. **Chat with the technician**, confirm bookings, track requests, and manage account settings.

## Running Locally

```bash
npm install
npm run dev
```

Build and type-check:

```bash
npm run lint
npm run build
```

## Environment Variables

See `.env.example`:

- `VITE_API_BASE_URL` — Backend authentication API base URL (default: `https://yalafix.147-45-79-108.sslip.io`)
- `VITE_EMERGENCY_NUMBER` — Emergency dial number shown for dangerous faults (default: `113`)
- `VITE_DEMO_DATA` — Set to `true` to show sample ongoing requests and active warranty cards on the Home screen and warranty counter on the Account screen

## Project Structure

```
src/
  main.tsx              App entry point
  App.tsx               Navigation stack & session gate
  theme.ts              Brand color tokens
  index.css             Tailwind v4 config, bundled Almarai font faces, animations
  core/                 JWT auth client, error mapping, validators, sanitizer, attempt limiter, dialer
  data/                 Domain models & sample repository
  i18n/                 English/Arabic dictionaries (311 keys each) & RTL/LTR context with CLDR plurals
  components/           Shared UI widgets, gear loader, OTP input, Leaflet map picker, language sheet, dialogs
  screens/              All app screens (onboarding, auth flows, home, orders, messages, account, AI chat, report, technicians, chat)
public/assets/          Bundled images & Almarai fonts
```
