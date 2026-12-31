# YalaFix Web Client

This directory contains the separate React / TypeScript / Vite web implementation of YalaFix.
It is an additional client for the platform; it does not replace the original Flutter mobile application.

## Requirements

- Bun (the committed `bun.lock` is the lockfile of record).

## Run locally

From the repository root:

```bash
cd web-client
bun install --frozen-lockfile
bun run dev
```

## Validation

Run from `web-client/`:

```bash
bun run lint
bun test
bun run build
```

The lint command runs ESLint and TypeScript checking. The test command runs the unit and SSR test suite.

## Environment variables

Copy `.env.example` to `.env.local` and adjust values for the target environment:

- `VITE_API_BASE_URL`: API base URL used by the web client. The example currently points to a temporary `sslip.io` host and must not be treated as the final production domain.
- `VITE_EMERGENCY_NUMBER`: emergency number displayed for dangerous faults (default `113`).
- `VITE_DEMO_DATA`: enables sample/demo content when set to `true`.

Never commit `.env.local` or credentials.

## Backend integration status

The Django backend is developed separately and is not included in this web-client directory. The web application contains client-side API code and tests, but tests that mock `/api/v1/*` do not establish that the real backend endpoints are complete or working. Do not interpret the proposed API contract as proof of backend implementation.

See the repository-level documents:

- [Platform architecture](../docs/PLATFORM_ARCHITECTURE.md)
- [Authentication API contract](../docs/AUTH_API_CONTRACT_V1.md)
- [Release candidate readiness](../docs/RELEASE_CANDIDATE_READINESS.md)
- [Web security and performance](../docs/WEB_SECURITY_AND_PERF.md)
