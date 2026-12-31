import React, { lazy, Suspense, useCallback, useEffect, useRef, useState } from 'react';
import { AuthProvider, useAuth } from './core/AuthContext';
import { type Technician } from './data/models';
import { LocaleProvider } from './i18n';
import { ErrorBoundary } from './components/ErrorBoundary';
import { ToastProvider } from './components/Toast';
import { AppLoadingView } from './components/GearMark';

const OnboardingScreen = lazy(() =>
  import('./screens/OnboardingScreen').then((m) => ({ default: m.OnboardingScreen })),
);
const WelcomeScreen = lazy(() =>
  import('./screens/WelcomeScreen').then((m) => ({ default: m.WelcomeScreen })),
);
const LoginScreen = lazy(() =>
  import('./screens/LoginScreen').then((m) => ({ default: m.LoginScreen })),
);
const VerifyEmailScreen = lazy(() =>
  import('./screens/VerifyEmailScreen').then((m) => ({ default: m.VerifyEmailScreen })),
);
const ForgotFlow = lazy(() =>
  import('./screens/ForgotFlow').then((m) => ({ default: m.ForgotFlow })),
);
const SignupFlow = lazy(() =>
  import('./screens/SignupFlow').then((m) => ({ default: m.SignupFlow })),
);
const PermissionsScreen = lazy(() =>
  import('./screens/PermissionsScreen').then((m) => ({ default: m.PermissionsScreen })),
);
const MainShell = lazy(() =>
  import('./screens/MainShell').then((m) => ({ default: m.MainShell })),
);
const NotificationsScreen = lazy(() =>
  import('./screens/MessagesScreen').then((m) => ({ default: m.NotificationsScreen })),
);
const AiChatScreen = lazy(() =>
  import('./screens/AiChatScreen').then((m) => ({ default: m.AiChatScreen })),
);
const ReportScreen = lazy(() =>
  import('./screens/ReportScreen').then((m) => ({ default: m.ReportScreen })),
);
const TechniciansScreen = lazy(() =>
  import('./screens/TechniciansScreen').then((m) => ({ default: m.TechniciansScreen })),
);
const TechnicianProfileScreen = lazy(() =>
  import('./screens/TechnicianProfileScreen').then((m) => ({
    default: m.TechnicianProfileScreen,
  })),
);
const TechChatScreen = lazy(() =>
  import('./screens/TechChatScreen').then((m) => ({ default: m.TechChatScreen })),
);
const ChangePasswordScreen = lazy(() =>
  import('./screens/ChangePasswordScreen').then((m) => ({ default: m.ChangePasswordScreen })),
);

export type Route =
  | { name: 'loading' }
  | { name: 'onboarding' }
  | { name: 'welcome' }
  | { name: 'login' }
  | { name: 'verifyEmail'; email: string; password: string; sendCodeOnOpen?: boolean }
  | { name: 'forgot' }
  | { name: 'signup' }
  | { name: 'permissions'; userName: string }
  | { name: 'main'; userName?: string }
  | { name: 'notifications' }
  | { name: 'aiChat'; userName?: string }
  | { name: 'report' }
  | { name: 'technicians' }
  | { name: 'techProfile'; tech: Technician }
  | { name: 'techChat'; tech: Technician; reportId?: string }
  | { name: 'changePassword'; email: string };

export const ROUTE_PATHS: Record<Route['name'], string> = {
  loading: '/',
  onboarding: '/onboarding',
  welcome: '/welcome',
  login: '/login',
  verifyEmail: '/verify-email',
  forgot: '/forgot',
  signup: '/signup',
  permissions: '/permissions',
  main: '/',
  notifications: '/notifications',
  aiChat: '/assistant',
  report: '/report',
  technicians: '/technicians',
  techProfile: '/technician',
  techChat: '/chat',
  changePassword: '/change-password',
};

const HISTORY_KEY = 'yalafixDepth';

export function resolveInitialRoute(
  pathname: string,
  user: { email: string; fullName: string } | null,
): Route {
  const normalized = pathname.replace(/\/+$/, '') || '/';
  if (user) {
    switch (normalized) {
      case '/notifications':
        return { name: 'notifications' };
      case '/assistant':
        return { name: 'aiChat', userName: user.fullName || undefined };
      case '/report':
        return { name: 'report' };
      case '/technicians':
        return { name: 'technicians' };
      case '/change-password':
        return { name: 'changePassword', email: user.email };
      default:
        return { name: 'main', userName: user.fullName || undefined };
    }
  }

  switch (normalized) {
    case '/welcome':
      return { name: 'welcome' };
    case '/login':
      return { name: 'login' };
    case '/forgot':
      return { name: 'forgot' };
    case '/signup':
      return { name: 'signup' };
    case '/onboarding':
    default:
      return { name: 'onboarding' };
  }
}

function writeHistoryState(mode: 'push' | 'replace', depth: number, routeName: Route['name']): void {
  if (typeof window === 'undefined' || !window.history) return;
  try {
    // Store only non-sensitive navigation metadata in history.state.
    const state = { [HISTORY_KEY]: depth, route: routeName };
    const url = ROUTE_PATHS[routeName] ?? '/';
    if (mode === 'push') {
      window.history.pushState(state, '', url);
    } else {
      window.history.replaceState(state, '', url);
    }
  } catch {
    // Ignore history API restrictions in sandboxed environments.
  }
}

function readHistoryDepth(state: unknown): number | null {
  if (typeof state !== 'object' || state === null) return null;
  const val = (state as Record<string, unknown>)[HISTORY_KEY];
  return typeof val === 'number' && Number.isFinite(val) && val >= 0 ? val : null;
}

const AppRouter: React.FC = () => {
  const { user, isRestoring } = useAuth();
  const [stack, setStack] = useState<Route[]>([{ name: 'loading' }]);
  const stackRef = useRef<Route[]>(stack);
  const initializedRef = useRef(false);
  const prevUserRef = useRef(user);

  useEffect(() => {
    stackRef.current = stack;
  }, [stack]);

  useEffect(() => {
    if (isRestoring || initializedRef.current) return;
    initializedRef.current = true;
    const pathname = typeof window !== 'undefined' ? window.location.pathname : '/';
    const initial = resolveInitialRoute(pathname, user);
    setStack([initial]);
    writeHistoryState('replace', 0, initial.name);
  }, [isRestoring, user]);

  useEffect(() => {
    const prevUser = prevUserRef.current;
    prevUserRef.current = user;
    if (!initializedRef.current || !prevUser || user) return;
    const currentName = stackRef.current[stackRef.current.length - 1]?.name;
    const guestRoutes: Route['name'][] = [
      'loading',
      'onboarding',
      'welcome',
      'login',
      'verifyEmail',
      'forgot',
      'signup',
    ];
    if (currentName && !guestRoutes.includes(currentName)) {
      setStack([{ name: 'welcome' }]);
      writeHistoryState('replace', 0, 'welcome');
    }
  }, [user]);

  useEffect(() => {
    const onPopState = (event: PopStateEvent) => {
      const targetDepth = readHistoryDepth(event.state);
      setStack((prev) => {
        if (prev.length > 1) {
          if (targetDepth !== null && targetDepth < prev.length - 1) {
            return prev.slice(0, Math.max(1, targetDepth + 1));
          }
          if (targetDepth !== null && targetDepth >= prev.length) {
            return prev;
          }
          return prev.slice(0, -1);
        }
        return [resolveInitialRoute(window.location.pathname, user)];
      });
    };
    window.addEventListener('popstate', onPopState);
    return () => window.removeEventListener('popstate', onPopState);
  }, [user]);

  const current = stack[stack.length - 1];

  const push = useCallback((route: Route) => {
    setStack((prev) => {
      const next = [...prev, route];
      writeHistoryState('push', next.length - 1, route.name);
      return next;
    });
  }, []);

  const pop = useCallback(() => {
    const prevStack = stackRef.current;
    if (prevStack.length <= 1) return;
    const historyDepth = readHistoryDepth(window.history?.state);
    if (historyDepth !== null && historyDepth > 0) {
      window.history.back();
      return;
    }
    setStack((prev) => (prev.length > 1 ? prev.slice(0, -1) : prev));
  }, []);

  const replaceTop = useCallback((route: Route) => {
    setStack((prev) => {
      const next = [...prev.slice(0, -1), route];
      writeHistoryState('replace', next.length - 1, route.name);
      return next;
    });
  }, []);

  const resetTo = useCallback((route: Route) => {
    setStack([route]);
    writeHistoryState('replace', 0, route.name);
  }, []);

  const handleBoundaryReset = useCallback(() => {
    if (stackRef.current.length > 1) {
      pop();
    } else {
      resetTo(user ? { name: 'main', userName: user.fullName || undefined } : { name: 'welcome' });
    }
  }, [pop, resetTo, user]);

  const renderRoute = () => {
    switch (current.name) {
      case 'loading':
        return <AppLoadingView />;
      case 'onboarding':
        return <OnboardingScreen onFinish={() => replaceTop({ name: 'welcome' })} />;
      case 'welcome':
        return (
          <WelcomeScreen
            onLogin={() => push({ name: 'login' })}
            onSignup={() => push({ name: 'signup' })}
          />
        );
      case 'login':
        return (
          <LoginScreen
            onBack={pop}
            onAuthenticated={() => {
              resetTo({ name: 'main' });
            }}
            onForgot={() => push({ name: 'forgot' })}
            onSignup={() => replaceTop({ name: 'signup' })}
            onVerifyEmail={(email, password) =>
              push({ name: 'verifyEmail', email, password, sendCodeOnOpen: true })
            }
          />
        );
      case 'verifyEmail':
        return (
          <VerifyEmailScreen
            email={current.email}
            password={current.password}
            sendCodeOnOpen={current.sendCodeOnOpen}
            onBack={pop}
            onVerified={() => {
              resetTo({ name: 'main' });
            }}
          />
        );
      case 'forgot':
        return <ForgotFlow onDone={pop} />;
      case 'signup':
        return (
          <SignupFlow
            onBack={pop}
            onLogin={() => replaceTop({ name: 'login' })}
            onComplete={(userName) => replaceTop({ name: 'permissions', userName })}
          />
        );
      case 'permissions':
        return (
          <PermissionsScreen
            userName={current.userName}
            onFinish={(userName) => resetTo({ name: 'main', userName })}
          />
        );
      case 'main':
        return (
          <MainShell
            userName={user?.fullName || current.userName}
            onStartDiagnosis={(name) => push({ name: 'aiChat', userName: name })}
            onRequestInstant={() => push({ name: 'technicians' })}
            onOpenNotifications={() => push({ name: 'notifications' })}
            onOpenChat={(tech) => push({ name: 'techChat', tech })}
            onSignedOut={() => resetTo({ name: 'welcome' })}
            onChangePassword={(email) => push({ name: 'changePassword', email })}
          />
        );
      case 'notifications':
        return <NotificationsScreen onBack={pop} />;
      case 'aiChat':
        return (
          <AiChatScreen
            userName={user?.fullName || current.userName}
            onBack={pop}
            onOpenReport={() => push({ name: 'report' })}
            onOpenTechnicians={() => push({ name: 'technicians' })}
          />
        );
      case 'report':
        return (
          <ReportScreen
            onBack={pop}
            onGoToChat={(tech, reportId) => push({ name: 'techChat', tech, reportId })}
          />
        );
      case 'technicians':
        return (
          <TechniciansScreen
            onBack={pop}
            onSelectTechnician={(tech) => push({ name: 'techProfile', tech })}
          />
        );
      case 'techProfile':
        return <TechnicianProfileScreen tech={current.tech} onBack={pop} />;
      case 'techChat':
        return (
          <TechChatScreen
            tech={current.tech}
            reportId={current.reportId}
            onBack={pop}
          />
        );
      case 'changePassword':
        return <ChangePasswordScreen email={current.email} onBack={pop} />;
    }
  };

  return (
    <main className="app-viewport overflow-x-clip">
      <ErrorBoundary key={current.name} onReset={handleBoundaryReset}>
        <div
          key={current.name}
          className={
            current.name === 'loading' || current.name === 'main'
              ? 'flex flex-1 flex-col'
              : 'anim-route-enter flex flex-1 flex-col'
          }
        >
          <Suspense fallback={<AppLoadingView />}>{renderRoute()}</Suspense>
        </div>
      </ErrorBoundary>
    </main>
  );
};

export function App() {
  return (
    <ErrorBoundary>
      <LocaleProvider>
        <AuthProvider>
          <ToastProvider>
            <AppRouter />
          </ToastProvider>
        </AuthProvider>
      </LocaleProvider>
    </ErrorBoundary>
  );
}

export default App;
