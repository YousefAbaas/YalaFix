import React, { useEffect, useId, useMemo, useState } from 'react';
import {
  AlertTriangle,
  Check,
  FileText,
  MessageSquare,
  Navigation,
  Paperclip,
  Search,
  Send,
  ShieldAlert,
  Star,
  Wrench,
  X,
} from 'lucide-react';
import { type Technician } from '../data/models';
import { getSampleData } from '../data/sampleData';
import { useI18n } from '../i18n';
import { AppColors, AppShadows } from '../theme';
import { ResultDialog } from '../components/ResultDialog';
import { useDialogA11y } from '../components/useDialogA11y';
import { AppTopBar, InfoCard, Pill, PrimaryButton, TechAvatar } from '../components/Widgets';

const REPORT_ID = 'TR-2048';

export const ReportScreen: React.FC<{
  onBack: () => void;
  onGoToChat: (tech: Technician, reportId: string) => void;
}> = ({ onBack, onGoToChat }) => {
  const i18n = useI18n();
  const { t, isRtl } = i18n;

  const [loading, setLoading] = useState(true);
  const [sheetOpen, setSheetOpen] = useState(false);
  const [sentTech, setSentTech] = useState<Technician | null>(null);
  const [selectedIdx, setSelectedIdx] = useState(0);
  const sheetTitleId = useId();
  const sheetRef = useDialogA11y<HTMLDivElement>(sheetOpen, () => setSheetOpen(false));

  useEffect(() => {
    const id = window.setTimeout(() => setLoading(false), 1600);
    return () => window.clearTimeout(id);
  }, []);

  const suggestedTechs = useMemo(() => {
    const sample = getSampleData(i18n);
    const plumber = sample.bestLeakPlumber;
    return [plumber, plumber, plumber];
  }, [i18n]);

  return (
    <div className="flex h-dvh flex-col bg-surface-soft">
      <AppTopBar title={t('reportDetailsTitle')} showBack onBack={onBack} />

      <div className="flex-1 overflow-y-auto p-3.5">
        {loading ? (
          <div className="space-y-3" aria-busy="true" aria-label={t('loading')}>
            <div className="skeleton-shimmer h-[96px] w-full rounded-[16px]" />
            <div className="skeleton-shimmer h-[132px] w-full rounded-[16px]" />
            <div className="skeleton-shimmer h-[172px] w-full rounded-[16px]" />
            <div className="skeleton-shimmer h-[112px] w-full rounded-[16px]" />
          </div>
        ) : (
          <div className="anim-fade-slide space-y-3 text-start">
            <InfoCard>
              <div className="flex items-center gap-2">
                <FileText size={20} color={AppColors.navy} aria-hidden="true" />
                <h2 className="text-[15.5px] font-extrabold text-ink">
                  {t('reportLeakTitle')}
                </h2>
              </div>
              <div className="mt-2.5">
                <Pill
                  text={t('severityLabel', { label: t('severityComplex') })}
                  icon={<AlertTriangle size={14} aria-hidden="true" />}
                  fg={AppColors.warn}
                  bg={AppColors.warnBg}
                />
              </div>
              <p className="mt-3 text-[13px] font-bold text-ink">
                {t('reportDescriptionLabel')}
              </p>
              <p className="mt-1 text-[13px] leading-[1.55] text-slate-600">
                {t('reportDescriptionText')}
              </p>
            </InfoCard>

            <InfoCard>
              <div className="flex items-center gap-2">
                <Search size={18} color={AppColors.primary} aria-hidden="true" />
                <h2 className="text-[14.5px] font-extrabold text-ink">
                  {t('reportDiagnosisTitle')}
                </h2>
              </div>
              <ul className="mt-2 space-y-1.5 text-[13px] leading-[1.55] text-ink">
                <li className="flex items-start gap-2">
                  <span aria-hidden="true" className="mt-2 h-1.5 w-1.5 shrink-0 rounded-full bg-slate-500" />
                  <span>{t('reportDiagnosisPoint1')}</span>
                </li>
                <li className="flex items-start gap-2">
                  <span aria-hidden="true" className="mt-2 h-1.5 w-1.5 shrink-0 rounded-full bg-slate-500" />
                  <span>{t('reportDiagnosisPoint2')}</span>
                </li>
              </ul>
            </InfoCard>

            <InfoCard>
              <div className="flex items-center gap-2">
                <ShieldAlert size={18} color={AppColors.primary} aria-hidden="true" />
                <h2 className="text-[14.5px] font-extrabold text-ink">
                  {t('safetyTitle')}
                </h2>
              </div>
              <div className="mt-2.5 space-y-2">
                {[t('safetyStep1'), t('safetyStep2'), t('safetyStep3')].map((s, idx) => (
                  <div key={idx} className="flex items-start gap-2.5 text-[13px] leading-[1.55]">
                    <span className="flex h-6 w-6 shrink-0 items-center justify-center rounded-full bg-warn-bg text-[12px] font-extrabold text-warn">
                      {idx + 1}
                    </span>
                    <span>{s}</span>
                  </div>
                ))}
              </div>
              <div className="mt-3 rounded-[12px] bg-warn-bg p-3 text-[12.5px] leading-[1.5] text-warn">
                {t('reportSafetyNote')}
              </div>
            </InfoCard>

            <InfoCard>
              <div className="flex items-center gap-2">
                <Wrench size={18} color={AppColors.primary} aria-hidden="true" />
                <h2 className="text-[14.5px] font-extrabold text-ink">
                  {t('requirementsTitle')}
                </h2>
              </div>
              <div className="mt-2 space-y-1.5 text-[13px] leading-[1.55]">
                <p>
                  <span className="font-bold text-navy">{t('requiredSpecialty')}: </span>
                  <span>{t('specialtyLeakPlumber')}</span>
                </p>
                <p>
                  <span className="font-bold text-navy">{t('estimatedDuration')}: </span>
                  <span>{t('durationRange')}</span>
                </p>
                <p>
                  <span className="font-bold text-navy">{t('expectedEquipment')}: </span>
                  <span>{t('equipmentList')}</span>
                </p>
              </div>
            </InfoCard>
          </div>
        )}
      </div>

      {!loading && (
        <div
          style={{ boxShadow: AppShadows.barTop }}
          className="anim-fade-slide shrink-0 bg-white px-4 pb-3.5 pt-3"
        >
          <PrimaryButton label={t('requestTechnician')} onClick={() => setSheetOpen(true)} />
        </div>
      )}

      {/* Suggested technicians sheet */}
      {sheetOpen && (
        <div className="fixed inset-0 z-50 flex items-end justify-center">
          <button
            type="button"
            tabIndex={-1}
            aria-label={isRtl ? 'إغلاق' : 'Close'}
            onClick={() => setSheetOpen(false)}
            className="fixed inset-0 bg-black/45"
          />
          <div
            ref={sheetRef}
            role="dialog"
            aria-modal="true"
            aria-labelledby={sheetTitleId}
            tabIndex={-1}
            className="anim-sheet relative z-10 flex max-h-[88dvh] w-full max-w-[430px] flex-col rounded-t-[24px] bg-white shadow-2xl focus:outline-none"
          >
            <div aria-hidden="true" className="mx-auto mt-2 h-1 w-10 rounded-full bg-dot-off" />
            <div className="flex items-start gap-2 px-4 pb-1.5 pt-2.5 text-start">
              <div className="flex-1">
                <h2 id={sheetTitleId} className="text-[17px] font-extrabold text-ink">
                  {t('suggestedTechsTitle')}
                </h2>
                <p className="mt-1 text-[13px] leading-[1.5] text-slate-600">
                  {t('suggestedTechsSubtitle')}
                </p>
              </div>
              <button
                type="button"
                aria-label={isRtl ? 'إغلاق' : 'Close'}
                onClick={() => setSheetOpen(false)}
                className="flex h-11 w-11 shrink-0 items-center justify-center rounded-full text-slate-600 hover:bg-slate-100 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-primary"
              >
                <X size={20} aria-hidden="true" />
              </button>
            </div>

            <div className="mx-4 my-1.5 flex items-center gap-2 rounded-[12px] bg-field px-3 py-2.5 text-[13px] text-ink">
              <Paperclip size={16} color={AppColors.primary} aria-hidden="true" />
              <span>{t('reportAttachedAuto')}</span>
            </div>

            <div
              role="radiogroup"
              aria-labelledby={sheetTitleId}
              className="flex-1 space-y-2.5 overflow-y-auto px-4 py-2"
            >
              {suggestedTechs.map((tech, idx) => {
                const selected = selectedIdx === idx;
                return (
                  <button
                    key={idx}
                    type="button"
                    role="radio"
                    aria-checked={selected}
                    onClick={() => setSelectedIdx(idx)}
                    className={`press-scale flex w-full items-center gap-3 rounded-[14px] border p-3.5 text-start transition-colors focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-primary ${
                      selected
                        ? 'border-[1.6px] border-primary bg-blue-50'
                        : 'border-line bg-white hover:bg-slate-50'
                    }`}
                  >
                    <span
                      aria-hidden="true"
                      className={`flex h-[22px] w-[22px] shrink-0 items-center justify-center rounded-full border-[1.5px] ${
                        selected
                          ? 'border-primary bg-primary text-white'
                          : 'border-dot-off bg-white'
                      }`}
                    >
                      {selected && <Check size={14} strokeWidth={3} />}
                    </span>
                    <div className="min-w-0 flex-1">
                      <div className="flex flex-wrap items-center gap-1.5">
                        <span className="text-[14px] font-extrabold text-ink">
                          {tech.name}
                        </span>
                        {idx === 0 && (
                          <Pill
                            text={t('bestMatch')}
                            fg={AppColors.success}
                            bg={AppColors.okBg}
                            fontSize={12}
                          />
                        )}
                      </div>
                      <p className="mt-0.5 text-[12.5px] text-slate-600">{tech.specialty}</p>
                      <div className="mt-1.5 flex items-center gap-1 text-[12px] text-ink">
                        <Star size={13} fill={AppColors.orange} color={AppColors.orange} aria-hidden="true" />
                        <span>
                          {tech.rating} ({tech.reviews}) •
                        </span>
                        <Navigation size={12} className="text-slate-600" aria-hidden="true" />
                        <span>{t('distanceAndEta', { km: tech.km, minutes: 15 })}</span>
                      </div>
                    </div>
                    <TechAvatar size={46} />
                  </button>
                );
              })}
            </div>

            <div className="px-4 pb-4 pt-2">
              <PrimaryButton
                label={t('sendReportTo', { name: suggestedTechs[selectedIdx].name })}
                icon={<Send size={17} aria-hidden="true" />}
                onClick={() => {
                  const chosen = suggestedTechs[selectedIdx];
                  setSheetOpen(false);
                  setSentTech(chosen);
                }}
              />
            </div>
          </div>
        </div>
      )}

      {/* Sent Confirmation Dialog */}
      {sentTech && (
        <ResultDialog
          title={t('reportSentTitle')}
          subtitle={t('reportSentBody')}
          body={
            <div className="flex items-center gap-2.5 rounded-[12px] bg-field p-3 text-start">
              <TechAvatar size={44} />
              <div className="min-w-0 flex-1">
                <p className="text-[14px] font-extrabold text-ink">{sentTech.name}</p>
                <p className="mt-0.5 text-[12px] text-slate-600">
                  {t('reportSentSummary', {
                    id: REPORT_ID,
                    eta: i18n.etaWithinMinutes(15),
                  })}
                </p>
              </div>
              <Pill
                text={t('sentLabel')}
                fg={AppColors.success}
                bg={AppColors.okBg}
                fontSize={12}
              />
            </div>
          }
          primaryLabel={t('goToChat')}
          primaryIcon={<MessageSquare size={17} aria-hidden="true" />}
          onClose={() => setSentTech(null)}
          onPrimary={() => {
            const tech = sentTech;
            setSentTech(null);
            onGoToChat(tech, REPORT_ID);
          }}
        />
      )}
    </div>
  );
};
