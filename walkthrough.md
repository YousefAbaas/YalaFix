# Security Summary

**Reviewed Files**: 48 TypeScript, CSS, HTML, and test files in `src/`, `index.html`, and `vite.config.ts`
**Issues Resolved**: 2 (plus 31 ESLint/a11y/hooks issues resolved in code)
**Dependency Audit**: `bun audit` checked 165 packages — **0 vulnerabilities found**

### Issues Resolved
| Area | File | Line | What Was Happening | Impact | Status | How It Was Fixed |
|---|---|---|---|---|---|---|
| Expired Session Route Persistence | `src/App.tsx` | 172 | When an authenticated session expired and cleared `user`, protected routes stayed mounted instead of returning to a guest screen. | Medium | Fixed | Added an effect that detects signed-in → signed-out transitions and resets protected routes to `/welcome`. |
| Incomplete Restored Session Validation | `src/core/authApi.ts` | 186 | Restored profile JSON from browser storage verified only `role`, not non-empty `id` and `email`. | Low | Fixed | Required non-empty `id`, `email`, and `role === 'CUSTOMER'` before trusting a restored session snapshot. |
| Browser Storage Auth Tokens | `src/core/authApi.ts` | 62 | Access and refresh tokens remain in `localStorage` because the current backend API does not yet issue `HttpOnly` refresh cookies for web clients. | High | Needs Follow-Up | Documented the exact backend cookie + CSRF migration path in `docs/RELEASE_CANDIDATE_READINESS.md`; existing mobile-compatible login flow remains working. |
| CSP Header Placement | `index.html` | 6 | Policy is delivered via `<meta>` tag, which cannot enforce `frame-ancestors`. | Medium | Needs Follow-Up | Documented moving CSP + `frame-ancestors 'none'` + HSTS/nosniff/Referrer-Policy to HTTP response headers at deployment. |
| Temporary API Hostname | `src/core/authApi.ts` | 1 | Default fallback `VITE_API_BASE_URL` uses `yalafix.147-45-79-108.sslip.io`. | Medium | Needs Follow-Up | Recommended configuring a dedicated HTTPS API domain at build time. |

### Safeguards Verified
| Area | File | How It's Protected |
|---|---|---|
| Production HTTPS Enforcement | `src/core/authApi.ts` | `resolveApiBaseUrl()` enforces `https:` in production builds and rejects malformed URLs. |
| Customer Role Enforcement | `src/core/authApi.ts` | Login and session restoration reject non-`CUSTOMER` accounts with `403 unsupported_role`. |
| Token Refresh Concurrency | `src/core/authApi.ts` | Single-flight `refreshOnce()` deduplicates concurrent 401 refresh requests and clears sessions on 400/401/403 refresh rejection. |
| Safe Error Messaging | `src/core/authErrorText.ts` | Maps stable error codes and HTTP status codes to localized strings without exposing raw server error messages. |
| Retry / Lockout Protection | `src/core/attemptLimiter.ts` | Exponential backoff lockout guards authentication submission flows against rapid repeated attempts. |
| Emergency URI Sanitization | `src/core/dialer.ts` | `sanitizeDialNumber()` strips everything outside `[\d+*#]` before building `tel:` URIs. |
| Safe Text Handling | `src/core/textSanitizer.ts` | Strips bidi override and control characters and caps length by Unicode code points; React JSX escapes rendered content. |
| Accessible Modal & Keyboard Controls | `src/components/LanguageSheet.tsx`, `ResultDialog.tsx`, `AccountScreen.tsx`, `AiChatScreen.tsx`, `ReportScreen.tsx` | Backdrops use native `<button>` siblings with `useDialogA11y` focus trapping, Escape dismissal, and scroll locking. |

## PoC Verification

### Protected Route Redirect After Session Expiry
| Field | Value |
|---|---|
| Issue Type | Stale Authenticated Route on Expired Session |
| Impact | Medium |
| Affected File | `src/App.tsx:172` |
| Test Scenario | Signed-in desktop user navigates to Account; mocked `/api/v1/auth/me` and `/api/v1/auth/refresh` both return `401`. |

#### How It Was Fixed
Added a state-transition effect in `AppRouter` that listens for `user` changing from authenticated to `null` after initialization and resets any protected route to `welcome` while replacing browser history safely.

#### Step-by-Step Trace
| Step | What Happens in the Code | Outcome |
|---|---|---|
| 1 | `AccountScreen` calls `refreshProfile()` → `GET /api/v1/auth/me` returns `401`. | Triggers `refreshOnce()` |
| 2 | `POST /api/v1/auth/refresh` returns `401`. | `authApi.ts:371` clears tokens, invalidates cache, invokes `onSessionCleared()` |
| 3 | `AuthContext` sets `user` to `null`. | Triggers `App.tsx:172` transition effect |
| 4 | Current route (`main`) is not in `guestRoutes`. | Resets stack to `welcome` and updates history URL to `/welcome` |

#### Conclusion
**Fix Verified** - Verified in headless Chromium (`scripts/e2e-verify.mjs`, Desktop 1280×800 test case: `PASS`, redirected cleanly to `/welcome` with `0` page errors).
