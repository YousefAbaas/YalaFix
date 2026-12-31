import React, { useEffect, useId, useMemo, useState } from 'react';
import {
  CheckCircle2,
  ChevronLeft,
  ChevronRight,
  Clock,
  Edit3,
  Globe,
  HelpCircle,
  Lock,
  LogOut,
  MapPin,
  Palette,
  Shield,
  Smartphone,
  Sun,
  User,
} from 'lucide-react';
import { ApiException } from '../core/authApi';
import { useAuth } from '../core/AuthContext';
import { authErrorText } from '../core/authErrorText';
import { OrderStatus } from '../data/models';
import { getSampleData, kDemoData } from '../data/sampleData';
import { useI18n } from '../i18n';
import { AppColors, AppShadows } from '../theme';
import { useToast } from '../components/Toast';
import { GearMark } from '../components/GearMark';
import { languageLabel, LanguageSheet } from '../components/LanguageSheet';
import { useDialogA11y } from '../components/useDialogA11y';

const SettingsChevron: React.FC<{ isRtl: boolean }> = React.memo(({ isRtl }) =>
  isRtl ? (
    <ChevronLeft size={20} className="shrink-0 text-slate-500" aria-hidden="true" />
  ) : (
    <ChevronRight size={20} className="shrink-0 text-slate-500" aria-hidden="true" />
  ),
);
SettingsChevron.displayName = 'SettingsChevron';

export const AccountScreen: React.FC<{
  onSignedOut: () => void;
  onChangePassword: (email: string) => void;
}> = ({ onSignedOut, onChangePassword }) => {
  const i18n = useI18n();
  const { t, isRtl, preference } = i18n;
  const { showMsg } = useToast();
  const { user: current, refreshProfile, logout, logoutAll } = useAuth();

  const [langOpen, setLangOpen] = useState(false);
  const [logoutAllOpen, setLogoutAllOpen] = useState(false);
  const [settledUserId, setSettledUserId] = useState<string | null>(null);
  const logoutTitleId = useId();
  const logoutDialogRef = useDialogA11y<HTMLDivElement>(logoutAllOpen, () =>
    setLogoutAllOpen(false),
  );

  const userId = current?.id ?? null;
  const profileLoading = Boolean(userId && settledUserId !== userId);

  useEffect(() => {
    if (!userId) return;
    const controller = new AbortController();
    refreshProfile({ signal: controller.signal })
      .catch(() => {
        // Offline, aborted, or expired: keep saved session profile.
      })
      .finally(() => {
        if (!controller.signal.aborted) setSettledUserId(userId);
      });
    return () => controller.abort();
  }, [userId, refreshProfile]);

  const { doneCount, ongoingCount, warranties } = useMemo(() => {
    if (!kDemoData) {
      return { doneCount: 0, ongoingCount: 0, warranties: 0 };
    }
    const orders = getSampleData(i18n).orders;
    return {
      doneCount: orders.filter((o) => o.status === OrderStatus.done).length,
      ongoingCount: orders.filter(
        (o) => o.status !== OrderStatus.done && o.status !== OrderStatus.cancelled,
      ).length,
      warranties: 1,
    };
  }, [i18n]);

  const displayName = current?.fullName.trim() ?? '';
  const email = current?.email ?? '';
  const initialSource = displayName || email;
  const initial = initialSource ? Array.from(initialSource)[0].toUpperCase() : '';

  const handleSignOut = async () => {
    await logout();
    onSignedOut();
  };

  const handleLogoutAll = async () => {
    setLogoutAllOpen(false);
    try {
      await logoutAll();
      onSignedOut();
    } catch (e) {
      if (e instanceof ApiException) showMsg(authErrorText(i18n, e));
      else showMsg(t('errGeneric'));
    }
  };

  return (
    <div className="flex-1 overflow-y-auto bg-bg-secondary pb-6">
      {/* Header with overlapping counters */}
      <div className="relative">
        <div
          className="relative h-[204px] overflow-hidden rounded-b-[24px] px-5 pt-4"
          style={{
            background: `linear-gradient(135deg, ${AppColors.primaryHover} 0%, ${AppColors.primary} 100%)`,
          }}
        >
          <div className="pointer-events-none absolute -end-[42px] -top-[46px] opacity-[0.07]">
            <GearMark size={190} color="#FFFFFF" />
          </div>

          <h1 className="relative z-10 text-start text-[18px] font-bold text-white">
            {t('navAccount')}
          </h1>

          <div className="relative z-10 mt-4 flex items-center gap-3.5">
            <div
              className="flex h-[74px] w-[74px] shrink-0 items-center justify-center rounded-full p-[3px] shadow-lg"
              style={{ backgroundColor: AppColors.amber }}
            >
              <div className="flex h-full w-full items-center justify-center rounded-full bg-white text-[28px] font-extrabold text-primary">
                {initial || <User size={32} color={AppColors.primary} aria-hidden="true" />}
              </div>
            </div>

            <div className="min-w-0 flex-1 text-start">
              {profileLoading && !displayName && !email ? (
                <div className="space-y-2" aria-hidden="true">
                  <div className="h-5 w-28 animate-pulse rounded bg-white/25" />
                  <div className="h-3.5 w-36 animate-pulse rounded bg-white/20" />
                </div>
              ) : (
                <>
                  {displayName && (
                    <p className="truncate text-[18px] font-extrabold leading-tight text-white">
                      {displayName}
                    </p>
                  )}
                  <p
                    dir="ltr"
                    className={`truncate text-start ${
                      displayName
                        ? 'text-[13px] font-medium text-white/90'
                        : 'text-[16px] font-bold text-white'
                    }`}
                  >
                    {email}
                  </p>
                </>
              )}
            </div>

            <button
              type="button"
              onClick={() => showMsg(t('comingSoonTab', { title: t('editProfile') }))}
              className="press-scale inline-flex min-h-[44px] shrink-0 items-center gap-1.5 rounded-full border border-white/30 bg-white/15 px-3.5 text-[13px] font-bold text-white transition-colors hover:bg-white/25 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-white"
            >
              <Edit3 size={15} aria-hidden="true" />
              <span>{t('editProfile')}</span>
            </button>
          </div>
        </div>

        {/* Stat counters overlapping the bottom of header */}
        <div className="-mt-[52px] grid grid-cols-3 gap-2.5 px-4">
          <div
            style={{ boxShadow: AppShadows.cardElevated }}
            className="relative z-10 rounded-[16px] bg-white px-3 py-3.5 text-start"
          >
            <div className="flex h-9 w-9 items-center justify-center rounded-full bg-[#E7F7EE] text-ok-green">
              <CheckCircle2 size={18} aria-hidden="true" />
            </div>
            <p className="mt-2.5 text-[24px] font-extrabold leading-none text-navy">
              {doneCount}
            </p>
            <p className="mt-1.5 text-[12px] leading-snug text-slate-600">
              {t('counterCompleted')}
            </p>
          </div>

          <div
            style={{ boxShadow: AppShadows.cardElevated }}
            className="relative z-10 rounded-[16px] bg-white px-3 py-3.5 text-start"
          >
            <div className="flex h-9 w-9 items-center justify-center rounded-full bg-[#E8EEFB] text-primary">
              <Clock size={18} aria-hidden="true" />
            </div>
            <p className="mt-2.5 text-[24px] font-extrabold leading-none text-navy">
              {ongoingCount}
            </p>
            <p className="mt-1.5 text-[12px] leading-snug text-slate-600">
              {t('counterOngoing')}
            </p>
          </div>

          <div
            style={{ boxShadow: AppShadows.cardElevated }}
            className="relative z-10 rounded-[16px] bg-white px-3 py-3.5 text-start"
          >
            <div className="flex h-9 w-9 items-center justify-center rounded-full bg-[#FFF4DC] text-warn">
              <Shield size={18} aria-hidden="true" />
            </div>
            <p className="mt-2.5 text-[24px] font-extrabold leading-none text-navy">
              {warranties}
            </p>
            <p className="mt-1.5 text-[12px] leading-snug text-slate-600">
              {t('counterWarranties')}
            </p>
          </div>
        </div>
      </div>

      {/* Grouped Settings Cards */}
      <div className="mt-5 space-y-3.5 px-4">
        <div
          style={{ boxShadow: AppShadows.card }}
          className="overflow-hidden rounded-[16px] bg-white"
        >
          <SettingsRow
            icon={<Globe size={20} color={AppColors.primary} aria-hidden="true" />}
            title={t('languageTitle')}
            subtitle={languageLabel(i18n, preference)}
            trailing={<SettingsChevron isRtl={isRtl} />}
            onClick={() => setLangOpen(true)}
          />
          <Divider />
          <SettingsRow
            icon={<Palette size={20} color={AppColors.primary} aria-hidden="true" />}
            title={t('appearanceTitle')}
            trailing={
              <div className="flex items-center gap-2">
                <Sun size={18} color={AppColors.amber} aria-hidden="true" />
                <SettingsChevron isRtl={isRtl} />
              </div>
            }
            onClick={() => showMsg(t('comingSoonTab', { title: t('appearanceTitle') }))}
          />
          <Divider />
          <SettingsRow
            icon={<MapPin size={20} color={AppColors.primary} aria-hidden="true" />}
            title={t('myCurrentLocation')}
            trailing={<SettingsChevron isRtl={isRtl} />}
            onClick={() => showMsg(t('comingSoonTab', { title: t('myCurrentLocation') }))}
          />
        </div>

        <div
          style={{ boxShadow: AppShadows.card }}
          className="overflow-hidden rounded-[16px] bg-white"
        >
          <SettingsRow
            icon={<HelpCircle size={20} color={AppColors.primary} aria-hidden="true" />}
            title={t('supportAndHelp')}
            trailing={<SettingsChevron isRtl={isRtl} />}
            onClick={() => showMsg(t('comingSoonTab', { title: t('supportAndHelp') }))}
          />
        </div>

        {current && (
          <div
            style={{ boxShadow: AppShadows.card }}
            className="overflow-hidden rounded-[16px] bg-white"
          >
            <SettingsRow
              icon={<Lock size={20} color={AppColors.primary} aria-hidden="true" />}
              title={t('changePasswordTitle')}
              trailing={<SettingsChevron isRtl={isRtl} />}
              onClick={() => onChangePassword(current.email)}
            />
            <Divider />
            <SettingsRow
              icon={<Smartphone size={20} color={AppColors.primary} aria-hidden="true" />}
              title={t('logoutAllTitle')}
              trailing={<SettingsChevron isRtl={isRtl} />}
              onClick={() => setLogoutAllOpen(true)}
            />
          </div>
        )}

        <button
          type="button"
          onClick={() => void handleSignOut()}
          className="press-scale mt-2 flex h-[52px] w-full items-center justify-center gap-2.5 rounded-[16px] border border-err-border bg-err-bg text-[15px] font-bold text-danger transition-colors hover:bg-danger-bg focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-danger"
        >
          <LogOut size={20} aria-hidden="true" />
          <span>{t('logout')}</span>
        </button>
      </div>

      <LanguageSheet open={langOpen} onClose={() => setLangOpen(false)} />

      {logoutAllOpen && (
        <div className="fixed inset-0 z-50 flex items-center justify-center p-6">
          <button
            type="button"
            tabIndex={-1}
            aria-label={t('dialogCancel')}
            onClick={() => setLogoutAllOpen(false)}
            className="fixed inset-0 bg-black/45"
          />
          <div
            ref={logoutDialogRef}
            role="dialog"
            aria-modal="true"
            aria-labelledby={logoutTitleId}
            tabIndex={-1}
            className="anim-dialog relative z-10 w-full max-w-[340px] rounded-[20px] bg-white p-6 text-start shadow-2xl focus:outline-none"
          >
            <h2 id={logoutTitleId} className="text-[18px] font-bold text-ink">
              {t('logoutAllTitle')}
            </h2>
            <p className="mt-2 text-[14px] leading-relaxed text-slate-600">
              {t('logoutAllBody')}
            </p>
            <div className="mt-5 flex justify-end gap-2">
              <button
                type="button"
                onClick={() => setLogoutAllOpen(false)}
                className="min-h-[44px] rounded-[12px] px-4 py-2 text-[14px] font-semibold text-slate-600 hover:bg-slate-100 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-primary"
              >
                {t('dialogCancel')}
              </button>
              <button
                type="button"
                onClick={() => void handleLogoutAll()}
                className="min-h-[44px] rounded-[12px] px-4 py-2 text-[14px] font-bold text-danger hover:bg-red-50 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-danger"
              >
                {t('logoutAllConfirm')}
              </button>
            </div>
          </div>
        </div>
      )}
    </div>
  );
};

const Divider: React.FC = () => <div className="ms-[68px] h-px bg-slate-100" />;

const SettingsRow: React.FC<{
  icon: React.ReactNode;
  title: string;
  subtitle?: string;
  trailing?: React.ReactNode;
  onClick: () => void;
}> = ({ icon, title, subtitle, trailing, onClick }) => (
  <button
    type="button"
    onClick={onClick}
    className="flex min-h-[56px] w-full items-center gap-3.5 px-3.5 py-3 text-start transition-colors hover:bg-slate-50 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-inset focus-visible:ring-primary"
  >
    <div className="flex h-10 w-10 shrink-0 items-center justify-center rounded-[12px] bg-action-subtle">
      {icon}
    </div>
    <div className="min-w-0 flex-1">
      <p className="text-[15px] font-semibold text-ink">{title}</p>
      {subtitle && <p className="mt-0.5 text-[12.5px] text-slate-600">{subtitle}</p>}
    </div>
    {trailing}
  </button>
);
