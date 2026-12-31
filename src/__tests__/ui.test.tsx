import { describe, expect, it } from 'bun:test';
import React from 'react';
import { renderToStaticMarkup } from 'react-dom/server';
import ar from '../i18n/ar.json';
import en from '../i18n/en.json';
import { LocaleProvider } from '../i18n';
import { AuthProvider } from '../core/AuthContext';
import { AuthApi, SessionStore } from '../core/authApi';
import { ToastProvider } from '../components/Toast';
import { ErrorBoundary } from '../components/ErrorBoundary';
import { LoginScreen } from '../screens/LoginScreen';
import { VerifyEmailScreen } from '../screens/VerifyEmailScreen';
import { ForgotFlow } from '../screens/ForgotFlow';
import { SignupFlow } from '../screens/SignupFlow';
import { MainShell } from '../screens/MainShell';
import { OrdersScreen } from '../screens/OrdersScreen';
import { resolveInitialRoute } from '../App';

class EmptyStore extends SessionStore {
  override get accessToken(): string | null {
    return null;
  }
  override get refreshToken(): string | null {
    return null;
  }
  override get userJson(): string | null {
    return null;
  }
}

function renderWithProviders(
  node: React.ReactElement,
  locale: 'ar' | 'en' = 'ar',
): string {
  const dict = locale === 'ar' ? ar : en;
  const api = new AuthApi(new EmptyStore());
  return renderToStaticMarkup(
    <ErrorBoundary>
      <LocaleProvider initialLocale={locale} initialDictionary={dict}>
        <AuthProvider api={api}>
          <ToastProvider>{node}</ToastProvider>
        </AuthProvider>
      </LocaleProvider>
    </ErrorBoundary>,
  );
}

describe('Routing helpers', () => {
  it('resolves direct initial routes safely for guest and authenticated users', () => {
    expect(resolveInitialRoute('/login', null).name).toBe('login');
    expect(resolveInitialRoute('/signup', null).name).toBe('signup');
    expect(resolveInitialRoute('/forgot', null).name).toBe('forgot');
    expect(resolveInitialRoute('/unknown', null).name).toBe('onboarding');

    const user = { email: 'a@b.com', fullName: 'Nadia' };
    expect(resolveInitialRoute('/assistant', user).name).toBe('aiChat');
    expect(resolveInitialRoute('/report', user).name).toBe('report');
    expect(resolveInitialRoute('/technicians', user).name).toBe('technicians');
    expect(resolveInitialRoute('/change-password', user).name).toBe('changePassword');
    expect(resolveInitialRoute('/login', user).name).toBe('main');
  });
});

describe('UI integration (RTL Arabic & LTR English SSR)', () => {
  it('transitions ErrorBoundary via getDerivedStateFromError and renders fallback UI', () => {
    const genericError = new Error('Test render boom');
    const derived = ErrorBoundary.getDerivedStateFromError(genericError);
    expect(derived.error).toBe(genericError);

    const genericBoundary = new ErrorBoundary({ children: <div>ok</div> });
    genericBoundary.state = derived;
    const genericHtml = renderToStaticMarkup(genericBoundary.render() as React.ReactElement);
    expect(genericHtml).toContain('role="alert"');
    expect(genericHtml).toContain('حدث خطأ غير متوقع');

    const chunkBoundary = new ErrorBoundary({ children: <div>ok</div> });
    chunkBoundary.state = ErrorBoundary.getDerivedStateFromError(
      new Error('Failed to fetch dynamically imported module: ./LocationPicker.js'),
    );
    const chunkHtml = renderToStaticMarkup(chunkBoundary.render() as React.ReactElement);
    expect(chunkHtml).toContain('role="alert"');
    expect(chunkHtml).toContain('تعذّر تحميل هذه الصفحة');
  });

  it('renders LoginScreen with accessible Back button, htmlFor labels, and keyboard-accessible password toggle', () => {
    const htmlAr = renderWithProviders(
      <LoginScreen
        onBack={() => {}}
        onAuthenticated={() => {}}
        onForgot={() => {}}
        onSignup={() => {}}
        onVerifyEmail={() => {}}
      />,
      'ar',
    );
    expect(htmlAr).toContain('aria-label="رجوع"');
    expect(htmlAr).toContain('aria-label="إظهار كلمة المرور"');
    expect(htmlAr).not.toContain('tabindex="-1"');
    expect(htmlAr).toContain('for=');

    const htmlEn = renderWithProviders(
      <LoginScreen
        onBack={() => {}}
        onAuthenticated={() => {}}
        onForgot={() => {}}
        onSignup={() => {}}
        onVerifyEmail={() => {}}
      />,
      'en',
    );
    expect(htmlEn).toContain('aria-label="Back"');
    expect(htmlEn).toContain('aria-label="Show password"');
  });

  it('renders VerifyEmailScreen and ForgotFlow as semantic forms with Back buttons and localized OTP label', () => {
    const verifyHtml = renderWithProviders(
      <VerifyEmailScreen
        email="user@mail.com"
        password="Password123!"
        onBack={() => {}}
        onVerified={() => {}}
      />,
      'ar',
    );
    expect(verifyHtml).toContain('<form');
    expect(verifyHtml).toContain('type="submit"');
    expect(verifyHtml).toContain('aria-label="رجوع"');
    expect(verifyHtml).toContain('aria-label="رمز التحقق من 6 أرقام"');

    const forgotHtml = renderWithProviders(<ForgotFlow onDone={() => {}} />, 'en');
    expect(forgotHtml).toContain('<form');
    expect(forgotHtml).toContain('type="submit"');
    expect(forgotHtml).toContain('aria-label="Back"');
  });

  it('renders SignupFlow with visible Back navigation', () => {
    const html = renderWithProviders(
      <SignupFlow onBack={() => {}} onLogin={() => {}} onComplete={() => {}} />,
      'en',
    );
    expect(html).toContain('aria-label="Back"');
    expect(html).toContain('Create account');
  });

  it('renders MainShell navigation pills with localized labels and aria-current without fixed 84px clipping', () => {
    const htmlEn = renderWithProviders(
      <MainShell
        userName="Tariq"
        onStartDiagnosis={() => {}}
        onRequestInstant={() => {}}
        onOpenNotifications={() => {}}
        onOpenChat={() => {}}
        onSignedOut={() => {}}
        onChangePassword={() => {}}
      />,
      'en',
    );
    expect(htmlEn).toContain('aria-label="Main navigation"');
    expect(htmlEn).toContain('aria-current="page"');
    expect(htmlEn).toContain('My requests');
    expect(htmlEn).not.toContain('w-[84px]');

    const htmlAr = renderWithProviders(
      <MainShell
        userName="طارق"
        onStartDiagnosis={() => {}}
        onRequestInstant={() => {}}
        onOpenNotifications={() => {}}
        onOpenChat={() => {}}
        onSignedOut={() => {}}
        onChangePassword={() => {}}
      />,
      'ar',
    );
    expect(htmlAr).toContain('aria-label="التنقل الرئيسي"');
    expect(htmlAr).toContain('طلباتي');
  });

  it('renders consistent empty state in OrdersScreen when VITE_DEMO_DATA is off', () => {
    const html = renderWithProviders(<OrdersScreen />, 'en');
    expect(html).toContain(en.ordersEmpty);
  });
});
