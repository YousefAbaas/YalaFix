import React, { lazy, Suspense, useCallback, useState } from 'react';
import { ClipboardList, Home, Mail, UserCircle } from 'lucide-react';
import { useAuth } from '../core/AuthContext';
import { type Technician } from '../data/models';
import { useI18n } from '../i18n';
import { AppShadows } from '../theme';
import { ErrorBoundary } from '../components/ErrorBoundary';
import { AppLoadingView } from '../components/GearMark';
import { HomeScreen } from './HomeScreen';

const OrdersScreen = lazy(() =>
  import('./OrdersScreen').then((m) => ({ default: m.OrdersScreen })),
);
const MessagesScreen = lazy(() =>
  import('./MessagesScreen').then((m) => ({ default: m.MessagesScreen })),
);
const AccountScreen = lazy(() =>
  import('./AccountScreen').then((m) => ({ default: m.AccountScreen })),
);

export const MainShell: React.FC<{
  userName?: string;
  onStartDiagnosis: (name: string) => void;
  onRequestInstant: () => void;
  onOpenNotifications: () => void;
  onOpenChat: (tech: Technician) => void;
  onSignedOut: () => void;
  onChangePassword: (email: string) => void;
}> = ({
  userName,
  onStartDiagnosis,
  onRequestInstant,
  onOpenNotifications,
  onOpenChat,
  onSignedOut,
  onChangePassword,
}) => {
  const { t, isRtl } = useI18n();
  const { user } = useAuth();
  const [tab, setTab] = useState(0);
  // Keep visited tabs mounted to preserve scroll position, filters, and loaded state.
  const [visited, setVisited] = useState<number[]>([0]);

  const selectTab = useCallback((index: number) => {
    setTab(index);
    setVisited((prev) => (prev.includes(index) ? prev : [...prev, index]));
  }, []);

  const liveUserName = user?.fullName.trim() || userName;

  const items = [
    { label: t('navHome'), Icon: Home },
    { label: t('navRequests'), Icon: ClipboardList },
    { label: t('navMessages'), Icon: Mail },
    { label: t('navAccount'), Icon: UserCircle },
  ];

  const renderTabPanel = (index: number, node: React.ReactNode) => {
    if (!visited.includes(index)) return null;
    const active = tab === index;
    return (
      <div
        role="tabpanel"
        aria-hidden={!active}
        className={active ? 'flex flex-1 flex-col overflow-hidden' : 'hidden'}
      >
        <ErrorBoundary>
          <Suspense fallback={<AppLoadingView label={t('loading')} />}>{node}</Suspense>
        </ErrorBoundary>
      </div>
    );
  };

  return (
    <div className="flex h-dvh flex-col overflow-hidden bg-white">
      <div className="flex flex-1 flex-col overflow-hidden">
        {renderTabPanel(
          0,
          <HomeScreen
            userName={liveUserName}
            onStartDiagnosis={onStartDiagnosis}
            onRequestInstant={onRequestInstant}
            onOpenNotifications={onOpenNotifications}
          />,
        )}
        {renderTabPanel(1, <OrdersScreen />)}
        {renderTabPanel(2, <MessagesScreen showBack={false} onOpenChat={onOpenChat} />)}
        {renderTabPanel(
          3,
          <AccountScreen
            onSignedOut={onSignedOut}
            onChangePassword={onChangePassword}
          />,
        )}
      </div>

      {/* Bottom pill navigation bar matching lib/screens/main_shell.dart */}
      <nav
        aria-label={isRtl ? 'التنقل الرئيسي' : 'Main navigation'}
        className="shrink-0 rounded-t-[16px] bg-blue-100 px-3 py-4"
        style={{ boxShadow: AppShadows.barTop }}
      >
        <div className="flex items-center justify-center gap-1.5">
          {items.map((item, i) => {
            const selected = tab === i;
            const Icon = item.Icon;
            return (
              <button
                key={i}
                type="button"
                aria-label={item.label}
                aria-current={selected ? 'page' : undefined}
                onClick={() => selectTab(i)}
                style={selected ? { boxShadow: AppShadows.primaryBtn } : undefined}
                className={`press-scale flex h-11 items-center justify-center rounded-full transition-all duration-200 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-primary focus-visible:ring-offset-1 ${
                  selected
                    ? 'min-w-[56px] shrink-0 bg-primary px-5 text-white'
                    : 'flex-auto bg-action-subtle px-2.5 text-navy hover:bg-white'
                }`}
              >
                {selected ? (
                  <Icon size={20} aria-hidden="true" />
                ) : (
                  <span className="whitespace-nowrap text-[12.5px] font-bold sm:text-[13px]">
                    {item.label}
                  </span>
                )}
              </button>
            );
          })}
        </div>
      </nav>
    </div>
  );
};
