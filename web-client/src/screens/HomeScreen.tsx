import React from 'react';
import {
  ArrowLeftCircle,
  Bell,
  Brain,
  Check,
  CheckSquare,
  FileText,
  HardHat,
  Laptop,
  Maximize2,
  ShieldCheck,
  Sparkles,
  User,
  Wrench,
} from 'lucide-react';
import { useAuth } from '../core/AuthContext';
import { kDemoData } from '../data/sampleData';
import { useI18n } from '../i18n';
import { AppColors, AppShadows } from '../theme';
import { useToast } from '../components/Toast';
import { EmptyState } from '../components/Widgets';

interface HomeRequest {
  title: string;
  date: string;
  done: boolean;
}

export const HomeScreen: React.FC<{
  userName?: string;
  onStartDiagnosis: (name: string) => void;
  onRequestInstant: () => void;
  onOpenNotifications: () => void;
}> = ({ userName, onStartDiagnosis, onRequestInstant, onOpenNotifications }) => {
  const { t, isRtl } = useI18n();
  const { showMsg } = useToast();
  const { user } = useAuth();

  const liveName = user?.fullName.trim() || userName?.trim() || '';
  const name = liveName.length > 0 ? liveName : t('defaultUserName');
  const requests: HomeRequest[] = kDemoData
    ? [
        { title: t('sampleRequestMicrowave'), date: '30/5/2026', done: true },
        { title: t('sampleRequestHeater'), date: '30/5/2026', done: false },
      ]
    : [];

  return (
    <div className="flex-1 overflow-y-auto bg-white pb-6 pt-3">
      {/* Header */}
      <header className="anim-fade-slide flex items-center gap-3 px-5">
        <div className="flex h-[50px] w-[50px] shrink-0 items-center justify-center rounded-full bg-slate-200">
          <User size={28} className="text-slate-600" aria-hidden="true" />
        </div>
        <div className="min-w-0 flex-1 text-start">
          <h1 className="truncate text-[20px] font-bold leading-[30px] text-ink">
            {t('greeting', { name })}
          </h1>
          <p className="text-[12.5px] leading-[20px] text-slate-600">{t('homeSubtitle')}</p>
        </div>
        <button
          type="button"
          onClick={onOpenNotifications}
          aria-label={t('notificationsTitle')}
          className="press-scale relative flex h-11 w-11 shrink-0 items-center justify-center rounded-full border border-slate-200 bg-white transition-colors hover:bg-slate-50 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-primary"
        >
          <Bell size={19} color={AppColors.primary} aria-hidden="true" />
          <span
            aria-hidden="true"
            className="absolute end-2.5 top-2.5 h-2 w-2 rounded-full bg-primary"
          />
        </button>
      </header>

      {/* Diagnosis Banner */}
      <section className="anim-fade-slide mt-4 px-5">
        <div
          className="rounded-[16px] border border-line bg-white p-4"
          style={{ boxShadow: AppShadows.cardElevated }}
        >
          <div className="flex items-start gap-3">
            <div className="flex h-11 w-11 shrink-0 items-center justify-center rounded-[12px] bg-blue-50">
              <Brain size={22} color={AppColors.primary} aria-hidden="true" />
            </div>
            <div className="min-w-0 flex-1 text-start">
              <h2 className="text-[16px] font-bold leading-[22px] text-ink">
                {t('homeProblemTitle')}
              </h2>
              <p className="mt-1 text-[14px] leading-[22px] text-slate-600">
                {t('homeProblemBody')}
              </p>
            </div>
          </div>

          <div className="mt-4 space-y-2.5">
            <button
              type="button"
              onClick={() => onStartDiagnosis(name)}
              style={{ boxShadow: AppShadows.primaryBtn }}
              className="press-scale flex h-[48px] w-full items-center justify-center gap-2 rounded-[12px] bg-primary text-[15px] font-bold text-white transition-colors hover:bg-primary-hover focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-primary focus-visible:ring-offset-2"
            >
              <Sparkles size={18} aria-hidden="true" />
              <span>{t('startNewDiagnosis')}</span>
            </button>
            <button
              type="button"
              onClick={onRequestInstant}
              className="press-scale flex h-[48px] w-full items-center justify-center gap-2.5 rounded-[12px] border border-primary bg-action-subtle text-[15px] font-bold text-primary-hover transition-colors hover:bg-blue-100/70 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-primary focus-visible:ring-offset-2"
            >
              <HardHat size={20} aria-hidden="true" />
              <span>{t('requestInstantTechnician')}</span>
            </button>
          </div>
        </div>
      </section>

      {/* Ongoing Requests Section */}
      <div className="flex items-center justify-between px-5 pb-3 pt-7">
        <h2 className="text-[15px] font-bold text-ink">{t('latestOngoingRequests')}</h2>
        <button
          type="button"
          onClick={() => showMsg(t('comingSoonTab', { title: t('viewMore') }))}
          className="flex min-h-[44px] items-center gap-1.5 rounded-[12px] px-2 text-[13.5px] font-semibold text-primary transition-colors hover:bg-blue-50 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-primary"
        >
          <span>{t('viewMore')}</span>
          <ArrowLeftCircle
            size={16}
            className={!isRtl ? '-scale-x-100' : undefined}
            aria-hidden="true"
          />
        </button>
      </div>

      {requests.length === 0 ? (
        <div className="px-5">
          <div className="flex h-[156px] items-center justify-center rounded-[16px] border border-dashed border-slate-200 bg-surface-soft/70">
            <EmptyState message={t('noRequests')} compact />
          </div>
        </div>
      ) : (
        <div className="space-y-3 px-5">
          {requests.map((r, i) => {
            const badgeBg = r.done ? AppColors.okPill : AppColors.slate200;
            const badgeFg = r.done ? AppColors.successDeep : AppColors.navy;
            return (
              <button
                key={i}
                type="button"
                onClick={() => showMsg(t('comingSoonRequestDetails'))}
                style={{ boxShadow: AppShadows.card }}
                className="press-scale block w-full overflow-hidden rounded-[16px] border border-line bg-white text-start focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-primary"
              >
                <div className="h-1 bg-primary" />
                <div className="p-4">
                  <div className="flex items-center gap-2">
                    <span className="flex-1 text-[14.5px] font-bold text-navy">{r.title}</span>
                    <span
                      style={{ backgroundColor: badgeBg, color: badgeFg }}
                      className="inline-flex items-center gap-1 rounded-full px-2.5 py-1 text-[12px] font-semibold"
                    >
                      {r.done ? (
                        <CheckSquare size={13} aria-hidden="true" />
                      ) : (
                        <Wrench size={13} aria-hidden="true" />
                      )}
                      <span>{r.done ? t('statusDone') : t('statusInProgress')}</span>
                    </span>
                  </div>
                  <div className="mt-3.5 flex items-center justify-between">
                    <span className="text-[13px] font-medium text-slate-600">{r.date}</span>
                    <span className="inline-flex items-center gap-1 text-[12.5px] font-semibold text-ink">
                      <span>{t('viewDetails')}</span>
                      <Maximize2 size={14} aria-hidden="true" />
                    </span>
                  </div>
                </div>
              </button>
            );
          })}
        </div>
      )}

      {/* Active Warranty Card (only shown when demo data has requests) */}
      {requests.length > 0 && (
        <>
          <div className="flex items-center justify-between px-5 pb-3 pt-7">
            <h2 className="text-[15px] font-bold text-ink">{t('latestActiveWarranty')}</h2>
            <button
              type="button"
              onClick={() => showMsg(t('comingSoonTab', { title: t('viewMore') }))}
              className="flex min-h-[44px] items-center gap-1.5 rounded-[12px] px-2 text-[13.5px] font-semibold text-primary transition-colors hover:bg-blue-50 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-primary"
            >
              <span>{t('viewMore')}</span>
              <ArrowLeftCircle
                size={16}
                className={!isRtl ? '-scale-x-100' : undefined}
                aria-hidden="true"
              />
            </button>
          </div>
          <div className="px-5">
            <div
              style={{ boxShadow: AppShadows.card }}
              className="overflow-hidden rounded-[16px] border border-line bg-white"
            >
              <div className="h-1 bg-[#15803D]" />
              <div className="flex items-center gap-3 px-4 py-3.5">
                <div className="flex h-12 w-12 shrink-0 items-center justify-center rounded-[12px] border border-[#D1FAE5] bg-[#ECFDF5] text-[#047857]">
                  <Laptop size={24} aria-hidden="true" />
                </div>
                <div className="min-w-0 flex-1 text-start">
                  <p className="truncate text-[16px] font-bold text-ink">
                    {t('sampleWarrantyItem')}
                  </p>
                  <span className="mt-0.5 inline-flex items-center gap-1 rounded-full border border-[#A7F3D0]/70 bg-[#ECFDF5] px-2 py-0.5 text-[12px] font-bold text-[#047857]">
                    <Check size={12} aria-hidden="true" />
                    <span>{t('warrantyValid')}</span>
                  </span>
                </div>
                <div className="flex h-8 w-8 shrink-0 items-center justify-center rounded-full border border-[#A7F3D0] bg-[#ECFDF5] text-[#047857]">
                  <ShieldCheck size={17} aria-hidden="true" />
                </div>
              </div>
              <div className="border-t border-slate-100 bg-slate-50/70 px-4 py-3.5">
                <div className="flex items-center justify-between gap-2 text-[12.5px]">
                  <span>
                    <span className="text-slate-600">{t('warrantyValidUntil')}</span>
                    <span className="font-bold text-ink">30/5/2026</span>
                  </span>
                  <span className="rounded-full bg-[#D1FAE5]/80 px-2.5 py-0.5 text-[12px] font-bold text-[#047857]">
                    {t('sampleWarrantyRemaining')}
                  </span>
                </div>
                <div className="mt-2 h-1.5 w-full overflow-hidden rounded-full bg-slate-200">
                  <div className="h-full w-[72%] rounded-full bg-[#10B981] transition-all duration-700" />
                </div>
                <div className="mt-4 flex items-center gap-2">
                  <button
                    type="button"
                    onClick={() =>
                      showMsg(t('comingSoonTab', { title: t('viewWarrantyDocument') }))
                    }
                    className="press-scale flex min-h-[44px] flex-1 items-center justify-center gap-1.5 rounded-[12px] bg-primary px-3 py-2 text-[12.5px] font-bold text-white transition-colors hover:bg-primary-hover focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-primary"
                  >
                    <FileText size={15} aria-hidden="true" />
                    <span>{t('viewWarrantyDocument')}</span>
                  </button>
                  <button
                    type="button"
                    onClick={() =>
                      showMsg(t('comingSoonTab', { title: t('requestMaintenance') }))
                    }
                    className="press-scale min-h-[44px] rounded-[12px] border border-slate-200 bg-white px-3.5 py-2 text-[12.5px] font-bold text-ink-soft transition-colors hover:bg-slate-50 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-primary"
                  >
                    {t('requestMaintenance')}
                  </button>
                </div>
              </div>
            </div>
          </div>
        </>
      )}
    </div>
  );
};
