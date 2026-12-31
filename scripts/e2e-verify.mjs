import http from 'node:http';
import fs from 'node:fs';
import path from 'node:path';
import { createRequire } from 'node:module';

const require = createRequire(import.meta.url);
const { chromium } = require('/usr/local/share/bun-global/node_modules/playwright');

const DIST_DIR = path.resolve('dist');
const SCREENSHOT_DIR = path.resolve('playwright-report/screenshots');
const EXECUTABLE_PATH =
  process.env.CHROMIUM_PATH ||
  '/ms-playwright/chromium_headless_shell-1247/chrome-headless-shell-linux64/chrome-headless-shell';

const MIME = {
  '.html': 'text/html; charset=utf-8',
  '.js': 'text/javascript; charset=utf-8',
  '.css': 'text/css; charset=utf-8',
  '.json': 'application/json; charset=utf-8',
  '.png': 'image/png',
  '.webp': 'image/webp',
  '.svg': 'image/svg+xml',
  '.ttf': 'font/ttf',
  '.woff2': 'font/woff2',
  '.ico': 'image/x-icon',
};

fs.mkdirSync(SCREENSHOT_DIR, { recursive: true });

function startStaticServer() {
  return new Promise((resolve) => {
    const server = http.createServer((req, res) => {
      const urlPath = (req.url || '/').split('?')[0];
      let filePath = path.join(DIST_DIR, urlPath === '/' ? 'index.html' : urlPath);
      if (!filePath.startsWith(DIST_DIR + path.sep) && filePath !== path.join(DIST_DIR, 'index.html')) {
        res.writeHead(403);
        res.end('Forbidden');
        return;
      }
      if (!fs.existsSync(filePath) || fs.statSync(filePath).isDirectory()) {
        filePath = path.join(DIST_DIR, 'index.html');
      }
      const ext = path.extname(filePath).toLowerCase();
      res.writeHead(200, { 'Content-Type': MIME[ext] || 'application/octet-stream' });
      fs.createReadStream(filePath).pipe(res);
    });
    server.listen(0, '127.0.0.1', () => {
      const addr = server.address();
      resolve({ server, url: `http://127.0.0.1:${addr.port}` });
    });
  });
}

function mockUser(locale = 'ar') {
  return {
    id: 'cust-test-1',
    email: 'customer@example.com',
    account_type: 'CUSTOMER',
    full_name: locale === 'ar' ? 'طارق العلي' : 'Tariq Al-Ali',
  };
}

async function setupApiMocks(page, state = {}) {
  const user = mockUser(state.locale || 'ar');
  await page.route('**/api/v1/**', async (route) => {
    const req = route.request();
    const url = req.url();
    const method = req.method();
    const bodyText = req.postData() || '{}';
    let body = {};
    try {
      body = JSON.parse(bodyText);
    } catch {
      body = {};
    }

    const json = (status, payload) =>
      route.fulfill({
        status,
        contentType: 'application/json',
        body: JSON.stringify(payload),
      });

    if (url.endsWith('/api/v1/auth/login') && method === 'POST') {
      if (state.loginMode === 'invalid') {
        return json(401, { success: false, error: { code: 'INVALID_CREDENTIALS', message: 'Bad login' } });
      }
      if (state.loginMode === 'unverified') {
        return json(403, { success: false, error: { code: 'EMAIL_NOT_VERIFIED', message: 'Verify email' } });
      }
      return json(200, {
        success: true,
        data: {
          access_token: 'mock-access-token',
          refresh_token: 'mock-refresh-token',
          user,
        },
      });
    }

    if (url.endsWith('/api/v1/auth/me') && method === 'GET') {
      if (state.meMode === 'expired') {
        return json(401, { success: false, error: { code: 'TOKEN_INVALID', message: 'Expired' } });
      }
      if (state.meMode === 'error500') {
        return json(500, { success: false, error: { code: 'SERVER_ERROR', message: 'Boom' } });
      }
      return json(200, { success: true, data: user });
    }

    if (url.endsWith('/api/v1/auth/refresh') && method === 'POST') {
      if (state.refreshMode === 'reject') {
        return json(401, { success: false, error: { code: 'TOKEN_INVALID', message: 'Revoked' } });
      }
      return json(200, {
        success: true,
        data: {
          access_token: 'mock-access-token-2',
          refresh_token: 'mock-refresh-token-2',
        },
      });
    }

    if (url.endsWith('/api/v1/auth/email/verification/request')) {
      return json(200, { success: true, data: {} });
    }
    if (url.endsWith('/api/v1/auth/email/verification/confirm')) {
      if (body.code === '000000') {
        return json(400, { success: false, error: { code: 'TOKEN_INVALID', message: 'Bad code' } });
      }
      return json(200, { success: true, data: {} });
    }
    if (url.endsWith('/api/v1/auth/password/forgot')) {
      return json(200, { success: true, data: {} });
    }
    if (url.endsWith('/api/v1/auth/password/reset')) {
      return json(200, { success: true, data: {} });
    }
    if (url.endsWith('/api/v1/auth/logout') || url.endsWith('/api/v1/auth/logout-all')) {
      return json(200, { success: true, data: {} });
    }
    if (url.endsWith('/api/v1/auth/register/customer')) {
      return json(201, { success: true, data: {} });
    }
    return json(404, { success: false, error: { code: 'NOT_FOUND', message: 'Unknown mock route' } });
  });

  // Stub external map tiles inside E2E so tests stay fast and offline-safe
  await page.route('https://*.basemaps.cartocdn.com/**', (route) =>
    route.fulfill({
      status: 200,
      contentType: 'image/png',
      body: Buffer.from(
        'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+ip1sAAAAASUVORK5CYII=',
        'base64',
      ),
    }),
  );
}

async function seedAuth(page, locale = 'ar') {
  const user = mockUser(locale);
  await page.addInitScript(
    ({ loc, usr }) => {
      localStorage.setItem('yalafix_locale', loc);
      localStorage.setItem('yalafix_access_token', 'mock-access-token');
      localStorage.setItem('yalafix_refresh_token', 'mock-refresh-token');
      localStorage.setItem('yalafix_user_profile', JSON.stringify(usr));
    },
    { loc: locale, usr: user },
  );
}

async function collectVitals(page) {
  return page.evaluate(async () => {
    await document.fonts.ready;
    const loadedFonts = Array.from(document.fonts)
      .filter((f) => f.status === 'loaded')
      .map((f) => `${f.family}:${f.weight}`);
    const imgs = Array.from(document.querySelectorAll('img')).map((img) => ({
      src: img.currentSrc || img.src,
      complete: img.complete,
      naturalWidth: img.naturalWidth,
      naturalHeight: img.naturalHeight,
    }));
    const resources = performance.getEntriesByType('resource').map((r) => ({
      name: r.name.replace(location.origin, ''),
      type: r.initiatorType,
      transferSize: r.transferSize || 0,
      encodedBodySize: r.encodedBodySize || 0,
    }));
    const nav = performance.getEntriesByType('navigation')[0];
    return {
      fcp: performance.getEntriesByName('first-contentful-paint')[0]?.startTime ?? null,
      lcp: window.__yalafixLcp ?? null,
      cls: window.__yalafixCls ?? 0,
      tbt: window.__yalafixTbt ?? 0,
      domContentLoaded: nav ? nav.domContentLoadedEventEnd : null,
      loadEvent: nav ? nav.loadEventEnd : null,
      loadedFonts,
      imgs,
      resources,
      overflowX: document.documentElement.scrollWidth > document.documentElement.clientWidth,
      dir: document.documentElement.dir,
      lang: document.documentElement.lang,
    };
  });
}

async function injectPerfObservers(page) {
  await page.addInitScript(() => {
    window.__yalafixLcp = null;
    window.__yalafixCls = 0;
    window.__yalafixTbt = 0;
    try {
      new PerformanceObserver((list) => {
        const entries = list.getEntries();
        if (entries.length) {
          window.__yalafixLcp = entries[entries.length - 1].startTime;
        }
      }).observe({ type: 'largest-contentful-paint', buffered: true });
    } catch {}
    try {
      new PerformanceObserver((list) => {
        for (const entry of list.getEntries()) {
          if (!entry.hadRecentInput) window.__yalafixCls += entry.value;
        }
      }).observe({ type: 'layout-shift', buffered: true });
    } catch {}
    try {
      new PerformanceObserver((list) => {
        for (const entry of list.getEntries()) {
          if (entry.duration > 50) window.__yalafixTbt += entry.duration - 50;
        }
      }).observe({ type: 'longtask', buffered: true });
    } catch {}
  });
}

function assert(cond, msg) {
  if (!cond) throw new Error(`ASSERTION FAILED: ${msg}`);
}

const results = [];
async function runCase(name, fn) {
  const start = Date.now();
  try {
    const meta = await fn();
    results.push({ name, status: 'PASS', ms: Date.now() - start, meta });
    console.log(`PASS [${Date.now() - start}ms] ${name}`);
  } catch (err) {
    results.push({ name, status: 'FAIL', ms: Date.now() - start, error: String(err) });
    console.error(`FAIL [${Date.now() - start}ms] ${name}: ${err}`);
  }
}

async function main() {
  const { server, url } = await startStaticServer();
  let browser;
  const consoleErrors = [];
  const pageErrors = [];
  const perfSummary = {};

  try {
    browser = await chromium.launch({
      executablePath: EXECUTABLE_PATH,
      headless: true,
      args: ['--no-sandbox', '--disable-setuid-sandbox', '--disable-dev-shm-usage'],
    });

    // 1. Mobile Arabic RTL (390x844) — Cold load + Onboarding + Auth + Forgot + Signup + Leaflet
    await runCase('Mobile AR RTL: Startup, Onboarding, Language Switch, Back/Forward', async () => {
      const ctx = await browser.newContext({
        viewport: { width: 390, height: 844 },
        locale: 'ar-SA',
      });
      const page = await ctx.newPage();
      await injectPerfObservers(page);
      page.on('console', (m) => {
        if (m.type() === 'error') consoleErrors.push({ case: 'ar-startup', text: m.text() });
      });
      page.on('pageerror', (e) => pageErrors.push({ case: 'ar-startup', text: String(e) }));
      await page.addInitScript(() => localStorage.setItem('yalafix_locale', 'ar'));
      await setupApiMocks(page, { locale: 'ar' });

      await page.goto(`${url}/onboarding`, { waitUntil: 'networkidle' });
      await page.waitForTimeout(350);
      const vitals = await collectVitals(page);
      perfSummary.onboardingAr = {
        fcpMs: vitals.fcp ? Math.round(vitals.fcp) : null,
        lcpMs: vitals.lcp ? Math.round(vitals.lcp) : null,
        cls: Number(vitals.cls.toFixed(4)),
        tbtMs: Math.round(vitals.tbt),
        loadedFonts: vitals.loadedFonts,
        webpCount: vitals.imgs.filter((i) => i.src.endsWith('.webp')).length,
        brokenImages: vitals.imgs.filter((i) => !i.complete || i.naturalWidth === 0).length,
        overflowX: vitals.overflowX,
      };
      assert(vitals.dir === 'rtl' && vitals.lang === 'ar', `Expected ar/rtl, got ${vitals.lang}/${vitals.dir}`);
      assert(!vitals.overflowX, 'Horizontal overflow detected on AR onboarding');
      assert(vitals.imgs.every((i) => i.complete && i.naturalWidth > 0), 'Broken image on onboarding');
      await page.screenshot({ path: path.join(SCREENSHOT_DIR, '01-mobile-ar-onboarding.png') });

      // Skip onboarding -> Welcome -> Login -> browser Back -> Forward
      await page.locator('button').first().click();
      await page.waitForURL('**/welcome');
      await page.waitForTimeout(250);
      await page.screenshot({ path: path.join(SCREENSHOT_DIR, '02-mobile-ar-welcome.png') });

      await page.getByRole('button', { name: /تسجيل الدخول/i }).click();
      await page.waitForURL('**/login');
      await page.waitForTimeout(250);
      await page.screenshot({ path: path.join(SCREENSHOT_DIR, '03-mobile-ar-login.png') });

      await page.goBack();
      await page.waitForURL('**/welcome');
      await page.goForward();
      await page.waitForURL('**/login');

      await ctx.close();
      return perfSummary.onboardingAr;
    });

    // 2. Auth flows (validation error, invalid credentials, unverified -> VerifyEmail, Forgot flow, Signup + lazy Leaflet)
    await runCase('Mobile AR RTL: Login validation/errors, VerifyEmail UI, ForgotFlow, Signup + Leaflet', async () => {
      const state = { locale: 'ar', loginMode: 'invalid' };
      const ctx = await browser.newContext({ viewport: { width: 390, height: 844 }, locale: 'ar-SA' });
      const page = await ctx.newPage();
      page.on('console', (m) => {
        if (m.type() === 'error') consoleErrors.push({ case: 'ar-auth', text: m.text() });
      });
      page.on('pageerror', (e) => pageErrors.push({ case: 'ar-auth', text: String(e) }));
      await page.addInitScript(() => localStorage.setItem('yalafix_locale', 'ar'));
      await setupApiMocks(page, state);

      await page.goto(`${url}/login`, { waitUntil: 'networkidle' });
      // Empty submit validation
      await page.locator('button[type="submit"]').click();
      await page.waitForTimeout(150);
      const alertVisible = await page.locator('[role="alert"], .text-err').count();
      assert(alertVisible > 0, 'Expected validation feedback on empty login submit');

      // Invalid credentials mocked error
      await page.locator('input[type="email"]').fill('customer@example.com');
      await page.locator('input[type="password"]').fill('StrongPass99');
      await page.locator('button[type="submit"]').click();
      await page.waitForTimeout(300);
      assert((await page.locator('[role="alert"]').count()) > 0, 'Expected error banner on 401');

      // Unverified email -> displays verifyNow button -> click transitions to VerifyEmailScreen
      state.loginMode = 'unverified';
      await page.locator('button[type="submit"]').click();
      await page.getByRole('button', { name: /تأكيد البريد|Verify email/i }).click();
      await page.waitForURL('**/verify-email');
      await page.waitForTimeout(300);
      const otpInput = page.locator('input[autocomplete="one-time-code"]');
      await otpInput.fill('123456');
      await page.screenshot({ path: path.join(SCREENSHOT_DIR, '04-mobile-ar-verify-email.png') });

      // Forgot flow
      await page.goto(`${url}/forgot`, { waitUntil: 'networkidle' });
      await page.waitForTimeout(250);
      assert((await page.locator('form').count()) > 0, 'Expected semantic form in ForgotFlow');
      assert((await page.getByRole('button', { name: 'رجوع' }).count()) > 0, 'Expected Back button in ForgotFlow');

      // Signup flow -> Step 0 MUST NOT load Leaflet yet; Step 1 MUST lazy-load Leaflet
      await page.goto(`${url}/signup`, { waitUntil: 'networkidle' });
      await page.waitForTimeout(300);
      const step0Resources = await page.evaluate(() =>
        performance.getEntriesByType('resource').map((r) => r.name),
      );
      const leafletLoadedOnStep0 = step0Resources.some((n) => n.includes('LocationPicker'));
      assert(!leafletLoadedOnStep0, 'LocationPicker chunk should NOT load on Signup Step 0');

      // Complete Step 0 fields -> submit -> VerifyEmail -> submit OTP -> Step 1 loads LocationPicker
      const inputs = page.locator('input');
      await inputs.nth(0).fill('أحمد خالد');
      await inputs.nth(1).fill('ahmed@example.com');
      await inputs.nth(2).fill('StrongPass99');
      await inputs.nth(3).fill('StrongPass99');
      await page.locator('input[type="checkbox"]').check();
      await page.getByRole('button', { name: 'التالي' }).click();
      await page.waitForTimeout(350);

      // Inside embedded VerifyEmailScreen (mock backend now treats account as verified)
      state.loginMode = 'ok';
      await page.locator('input[autocomplete="one-time-code"]').fill('123456');
      await page.locator('button[type="submit"]').click();
      await page.waitForTimeout(700);

      const step1Resources = await page.evaluate(() =>
        performance.getEntriesByType('resource').map((r) => r.name),
      );
      const leafletLoadedOnStep1 = step1Resources.some((n) => n.includes('LocationPicker'));
      assert(leafletLoadedOnStep1, 'Expected LocationPicker lazy chunk to load on Signup Step 1');
      await page.screenshot({ path: path.join(SCREENSHOT_DIR, '05-mobile-ar-signup-map.png') });

      await ctx.close();
      return { leafletLoadedOnStep0, leafletLoadedOnStep1 };
    });

    // 3. Mobile Arabic RTL Authenticated Shell & Secondary Screens
    await runCase('Mobile AR RTL: MainShell, Orders, Messages, Notifications, Account, Dialogs, Techs, Report, AI Chat', async () => {
      const ctx = await browser.newContext({ viewport: { width: 390, height: 844 }, locale: 'ar-SA' });
      const page = await ctx.newPage();
      await injectPerfObservers(page);
      page.on('console', (m) => {
        if (m.type() === 'error') consoleErrors.push({ case: 'ar-main', text: m.text() });
      });
      page.on('pageerror', (e) => pageErrors.push({ case: 'ar-main', text: String(e) }));
      await seedAuth(page, 'ar');
      await setupApiMocks(page, { locale: 'ar' });

      await page.goto(`${url}/`, { waitUntil: 'networkidle' });
      await page.waitForTimeout(400);
      const homeVitals = await collectVitals(page);
      perfSummary.homeAr = {
        lcpMs: homeVitals.lcp ? Math.round(homeVitals.lcp) : null,
        cls: Number(homeVitals.cls.toFixed(4)),
        tbtMs: Math.round(homeVitals.tbt),
        overflowX: homeVitals.overflowX,
      };
      assert(!homeVitals.overflowX, 'Overflow on AR Home');
      await page.screenshot({ path: path.join(SCREENSHOT_DIR, '07-mobile-ar-home.png') });

      // Tabs: Orders, Messages, Account
      const navButtons = page.locator('nav[aria-label="التنقل الرئيسي"] button');
      assert((await navButtons.count()) === 4, 'Expected 4 nav buttons in MainShell');

      await navButtons.nth(1).click();
      await page.waitForTimeout(250);
      await page.screenshot({ path: path.join(SCREENSHOT_DIR, '08-mobile-ar-orders.png') });

      await navButtons.nth(2).click();
      await page.waitForTimeout(250);
      await page.screenshot({ path: path.join(SCREENSHOT_DIR, '09-mobile-ar-messages.png') });

      await navButtons.nth(3).click();
      await page.waitForTimeout(400);
      await page.screenshot({ path: path.join(SCREENSHOT_DIR, '10-mobile-ar-account.png') });

      // Open Language sheet -> verify role="dialog" + Escape dismiss
      await page.getByRole('button', { name: /اللغة|Language/i }).click();
      await page.waitForTimeout(200);
      assert((await page.locator('[role="dialog"]').count()) === 1, 'Expected LanguageSheet dialog');
      await page.keyboard.press('Escape');
      await page.waitForTimeout(200);
      assert((await page.locator('[role="dialog"]').count()) === 0, 'Expected Escape to close LanguageSheet');

      // Notifications
      await page.goto(`${url}/notifications`, { waitUntil: 'networkidle' });
      await page.waitForTimeout(250);
      await page.screenshot({ path: path.join(SCREENSHOT_DIR, '11-mobile-ar-notifications.png') });

      // Smart Assistant + History Drawer
      await page.goto(`${url}/assistant`, { waitUntil: 'networkidle' });
      await page.waitForTimeout(300);
      await page.getByRole('textbox').fill('المكيف لا يبرد');
      await page.getByRole('button', { name: 'إرسال' }).click();
      await page.waitForTimeout(350);
      await page.screenshot({ path: path.join(SCREENSHOT_DIR, '12-mobile-ar-ai-chat.png') });
      const drawerToggle = page.locator('header button').nth(1);
      if (await drawerToggle.count()) {
        await drawerToggle.click();
        await page.waitForTimeout(250);
        if ((await page.locator('[role="dialog"]').count()) > 0) {
          await page.screenshot({ path: path.join(SCREENSHOT_DIR, '13-mobile-ar-ai-drawer.png') });
          await page.keyboard.press('Escape');
          await page.waitForTimeout(200);
        }
      }

      // Report Screen (wait for simulated loading -> content -> sheet)
      await page.goto(`${url}/report`, { waitUntil: 'networkidle' });
      await page.waitForTimeout(1900);
      await page.screenshot({ path: path.join(SCREENSHOT_DIR, '14-mobile-ar-report.png') });

      // Technicians directory + Technician profile
      await page.goto(`${url}/technicians`, { waitUntil: 'networkidle' });
      await page.waitForTimeout(300);
      await page.screenshot({ path: path.join(SCREENSHOT_DIR, '15-mobile-ar-technicians.png') });
      const firstTechCard = page.locator('article button').first();
      if (await firstTechCard.count()) {
        await firstTechCard.click();
        await page.waitForTimeout(300);
        await page.screenshot({ path: path.join(SCREENSHOT_DIR, '16-mobile-ar-tech-profile.png') });
      }

      await ctx.close();
      return perfSummary.homeAr;
    });

    // 4. Mobile English LTR (390x844) — Verify LTR nav pill clipping fixed + language switch + overflow
    await runCase('Mobile EN LTR: MainShell nav pill layout, Language Switch AR<->EN, zero clipping', async () => {
      const ctx = await browser.newContext({ viewport: { width: 390, height: 844 }, locale: 'en-US' });
      const page = await ctx.newPage();
      await injectPerfObservers(page);
      page.on('console', (m) => {
        if (m.type() === 'error') consoleErrors.push({ case: 'en-main', text: m.text() });
      });
      page.on('pageerror', (e) => pageErrors.push({ case: 'en-main', text: String(e) }));
      await seedAuth(page, 'en');
      await setupApiMocks(page, { locale: 'en' });

      await page.goto(`${url}/`, { waitUntil: 'networkidle' });
      await page.waitForTimeout(350);
      const vitals = await collectVitals(page);
      assert(vitals.dir === 'ltr' && vitals.lang === 'en', `Expected en/ltr, got ${vitals.lang}/${vitals.dir}`);
      assert(!vitals.overflowX, 'Overflow on EN Home');
      await page.screenshot({ path: path.join(SCREENSHOT_DIR, '17-mobile-en-home.png') });

      // Click "My requests" pill and confirm label isn't clipped horizontally
      const nav = page.locator('nav[aria-label="Main navigation"]');
      const requestsBtn = nav.getByRole('button', { name: /My requests/i });
      await requestsBtn.click();
      await page.waitForTimeout(250);
      const navBox = await nav.boundingBox();
      const btnClipCheck = await requestsBtn.evaluate((el) => ({
        scrollWidth: el.scrollWidth,
        clientWidth: el.clientWidth,
        text: el.textContent?.trim(),
      }));
      const navOverflow = await nav.evaluate((el) => el.scrollWidth > el.clientWidth + 1);
      assert(!navOverflow, `EN nav bar overflows horizontally: ${JSON.stringify({ navBox, btnClipCheck })}`);
      await page.screenshot({ path: path.join(SCREENSHOT_DIR, '18-mobile-en-orders-nav.png') });

      // Switch to Arabic via Account -> Language sheet
      await nav.getByRole('button', { name: /Account/i }).click();
      await page.waitForTimeout(300);
      await page.getByRole('button', { name: /Language/i }).click();
      await page.waitForTimeout(200);
      await page.getByRole('radio', { name: /العربية/i }).click();
      await page.waitForTimeout(300);
      const dirAfter = await page.evaluate(() => document.documentElement.dir);
      assert(dirAfter === 'rtl', `Expected dir=rtl after switching to Arabic, got ${dirAfter}`);

      await ctx.close();
      return { btnClipCheck, navOverflow, dirAfter };
    });

    // 5. Desktop Responsive (1280x800) + Auth Session Expiry Handling
    await runCase('Desktop 1280x800: Centered viewport, zero overflow, session expiry redirects to welcome', async () => {
      const state = { locale: 'en', meMode: 'expired', refreshMode: 'reject' };
      const ctx = await browser.newContext({ viewport: { width: 1280, height: 800 }, locale: 'en-US' });
      const page = await ctx.newPage();
      await injectPerfObservers(page);
      page.on('console', (m) => {
        if (m.type() === 'error') consoleErrors.push({ case: 'desktop', text: m.text() });
      });
      page.on('pageerror', (e) => pageErrors.push({ case: 'desktop', text: String(e) }));
      await seedAuth(page, 'en');
      await setupApiMocks(page, state);

      await page.goto(`${url}/`, { waitUntil: 'networkidle' });
      await page.waitForTimeout(350);
      const vitals = await collectVitals(page);
      perfSummary.desktopEn = {
        lcpMs: vitals.lcp ? Math.round(vitals.lcp) : null,
        cls: Number(vitals.cls.toFixed(4)),
        tbtMs: Math.round(vitals.tbt),
        overflowX: vitals.overflowX,
      };
      assert(!vitals.overflowX, 'Overflow on Desktop 1280x800');
      await page.screenshot({ path: path.join(SCREENSHOT_DIR, '19-desktop-en-home.png') });

      // Trigger Account tab -> /me returns 401 -> refresh returns 401 -> session clears -> redirects to /welcome
      await page.locator('nav[aria-label="Main navigation"] button').nth(3).click();
      await page.waitForURL('**/welcome', { timeout: 5000 });
      await page.waitForTimeout(250);
      await page.screenshot({ path: path.join(SCREENSHOT_DIR, '20-desktop-en-session-expired.png') });

      await ctx.close();
      return perfSummary.desktopEn;
    });
  } finally {
    if (browser) await browser.close();
    server.close();
  }

  const report = {
    summary: {
      total: results.length,
      passed: results.filter((r) => r.status === 'PASS').length,
      failed: results.filter((r) => r.status === 'FAIL').length,
      consoleErrorsCount: consoleErrors.length,
      pageErrorsCount: pageErrors.length,
    },
    perfSummary,
    results,
    consoleErrors,
    pageErrors,
  };
  fs.writeFileSync(path.resolve('playwright-report/results.json'), JSON.stringify(report, null, 2));
  console.log('\n--- SUMMARY ---');
  console.log(JSON.stringify(report.summary, null, 2));
  console.log(JSON.stringify(perfSummary, null, 2));
  if (consoleErrors.length) console.log('CONSOLE ERRORS:', consoleErrors);
  if (pageErrors.length) console.log('PAGE ERRORS:', pageErrors);
  if (report.summary.failed > 0 || pageErrors.length > 0) {
    process.exit(1);
  }
}

main().catch((e) => {
  console.error(e);
  process.exit(1);
});
