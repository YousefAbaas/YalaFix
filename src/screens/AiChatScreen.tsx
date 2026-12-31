import React, { useCallback, useEffect, useId, useMemo, useRef, useState } from 'react';
import {
  AlertTriangle,
  Check,
  ChevronLeft,
  ChevronRight,
  Edit,
  FileText,
  Flame,
  Info,
  Menu,
  MessageSquare,
  Phone,
  Search,
  ShieldCheck,
  Sparkles,
  Wrench,
  X,
} from 'lucide-react';
import { civilDefenseNumber, dial } from '../core/dialer';
import { sanitizeChatText } from '../core/textSanitizer';
import { type Diagnosis, Severity } from '../data/models';
import { getSampleData } from '../data/sampleData';
import { useI18n } from '../i18n';
import { AppColors, AppShadows } from '../theme';
import { useToast } from '../components/Toast';
import { ChatComposer } from '../components/ChatComposer';
import { useDialogA11y } from '../components/useDialogA11y';
import { PrimaryButton } from '../components/Widgets';

type ChatEntry =
  | { id: number; kind: 'text'; text: string; fromUser: boolean; at: Date }
  | { id: number; kind: 'diagnosis'; diagnosis: Diagnosis; at: Date };

interface SevStyle {
  chipBg: string;
  chipBorder: string;
  pillBg: string;
  pillText: string;
  iconBg: string;
  label: string;
  cardIconBg: string;
  cardIconFg: string;
  badgeBg: string;
  badgeBorder: string;
  badgeText: string;
  warnBg: string;
  warnBorder: string;
  warnText: string;
  warnIcon: string;
}

function getSevStyle(s: Severity): SevStyle {
  switch (s) {
    case Severity.simple:
      return {
        chipBg: '#ECFDF5',
        chipBorder: '#A7F3D0',
        pillBg: AppColors.okPill,
        pillText: '#15803D',
        iconBg: '#10B981',
        label: '#064E3B',
        cardIconBg: '#EEF2FF',
        cardIconFg: AppColors.indigo,
        badgeBg: '#EEF2FF',
        badgeBorder: '#C7D2FE',
        badgeText: AppColors.indigo,
        warnBg: 'rgba(255,251,235,0.92)',
        warnBorder: 'rgba(241,245,249,0.9)',
        warnText: '#92400E',
        warnIcon: '#D97706',
      };
    case Severity.complex:
      return {
        chipBg: '#FFFBEB',
        chipBorder: 'rgba(252,211,77,0.85)',
        pillBg: '#FEF3C7',
        pillText: AppColors.warn,
        iconBg: '#F59E0B',
        label: '#78350F',
        cardIconBg: '#FFFBEB',
        cardIconFg: '#D97706',
        badgeBg: '#FFFBEB',
        badgeBorder: 'rgba(253,230,138,0.85)',
        badgeText: AppColors.warn,
        warnBg: 'rgba(255,251,235,0.95)',
        warnBorder: 'rgba(241,245,249,0.9)',
        warnText: '#78350F',
        warnIcon: '#D97706',
      };
    case Severity.danger:
      return {
        chipBg: '#FFF1F2',
        chipBorder: '#FECDD3',
        pillBg: '#FFE4E6',
        pillText: '#9F1239',
        iconBg: '#E11D48',
        label: '#881337',
        cardIconBg: '#FFF1F2',
        cardIconFg: '#E11D48',
        badgeBg: '#FFF1F2',
        badgeBorder: '#FECDD3',
        badgeText: '#9F1239',
        warnBg: '#FFF1F2',
        warnBorder: '#FECDD3',
        warnText: '#881337',
        warnIcon: '#E11D48',
      };
  }
}

export const AiChatScreen: React.FC<{
  userName?: string;
  onBack: () => void;
  onOpenReport: () => void;
  onOpenTechnicians: () => void;
}> = ({ userName, onBack, onOpenReport, onOpenTechnicians }) => {
  const i18n = useI18n();
  const { t, locale, isRtl } = i18n;
  const { showMsg } = useToast();

  const nextIdRef = useRef(1);
  const welcomeEntry = useCallback(
    (): ChatEntry => ({
      id: nextIdRef.current++,
      kind: 'text',
      text: t('assistantWelcome', { name: userName || t('defaultUserName') }),
      fromUser: false,
      at: new Date(),
    }),
    [t, userName],
  );

  const [entries, setEntries] = useState<ChatEntry[]>(() => [
    {
      id: 0,
      kind: 'text',
      text: t('assistantWelcome', { name: userName || t('defaultUserName') }),
      fromUser: false,
      at: new Date(),
    },
  ]);
  const [typing, setTyping] = useState(false);
  const [drawerOpen, setDrawerOpen] = useState(false);

  const drawerTitleId = useId();
  const drawerRef = useDialogA11y<HTMLElement>(drawerOpen, () => setDrawerOpen(false));

  const timerRef = useRef<number | null>(null);
  const endRef = useRef<HTMLDivElement | null>(null);

  useEffect(() => {
    const prefersReduced =
      typeof window !== 'undefined' &&
      window.matchMedia?.('(prefers-reduced-motion: reduce)').matches;
    endRef.current?.scrollIntoView({ behavior: prefersReduced ? 'auto' : 'smooth' });
  }, [entries, typing]);

  useEffect(() => {
    return () => {
      if (timerRef.current) window.clearTimeout(timerRef.current);
    };
  }, []);

  const fmtTime = useCallback(
    (d: Date) =>
      d.toLocaleTimeString(locale === 'ar' ? 'ar-SA' : 'en-US', {
        hour: 'numeric',
        minute: '2-digit',
      }),
    [locale],
  );

  const toDigits = useCallback(
    (n: number) =>
      locale === 'ar'
        ? String(n)
            .split('')
            .map((c) => String.fromCharCode(c.charCodeAt(0) - 0x30 + 0x0660))
            .join('')
        : String(n),
    [locale],
  );

  const send = useCallback(
    (rawText: string) => {
      const clean = sanitizeChatText(rawText);
      if (!clean || typing) return;
      setEntries((prev) => [
        ...prev,
        { id: nextIdRef.current++, kind: 'text', text: clean, fromUser: true, at: new Date() },
      ]);
      setTyping(true);
      // TODO: replace with real diagnosis API call.
      timerRef.current = window.setTimeout(() => {
        const diagnosis = getSampleData(i18n).diagnose(clean);
        setTyping(false);
        setEntries((prev) => [
          ...prev,
          { id: nextIdRef.current++, kind: 'diagnosis', diagnosis, at: new Date() },
        ]);
      }, 1500);
    },
    [i18n, typing],
  );

  const newChat = () => {
    if (timerRef.current) window.clearTimeout(timerRef.current);
    setTyping(false);
    setEntries([welcomeEntry()]);
    setDrawerOpen(false);
  };

  const handleResolved = () => {
    setEntries((prev) => [
      ...prev,
      {
        id: nextIdRef.current++,
        kind: 'text',
        text: t('assistantResolved'),
        fromUser: false,
        at: new Date(),
      },
    ]);
  };

  const handleCameraUnavailable = useCallback(() => {
    showMsg(
      isRtl
        ? 'إرفاق الصور غير متاح حالياً. يمكنك وصف العطل نصياً.'
        : 'Photo attachments are not available yet. Please describe the issue in text.',
    );
  }, [isRtl, showMsg]);

  const handleMicUnavailable = useCallback(() => {
    showMsg(
      isRtl
        ? 'الرسائل الصوتية غير متاحة حالياً. يمكنك وصف العطل نصياً.'
        : 'Voice notes are not available yet. Please describe the issue in text.',
    );
  }, [isRtl, showMsg]);

  const historyGroups = useMemo(() => getSampleData(i18n).history, [i18n]);

  return (
    <div className="relative flex h-dvh flex-col bg-bg-secondary">
      {/* Header */}
      <header
        style={{ boxShadow: AppShadows.header }}
        className="flex shrink-0 items-center gap-2.5 rounded-b-[16px] border-b border-chat-teal/25 bg-white px-4 py-3"
      >
        <div className="h-[46px] w-[46px] shrink-0 overflow-hidden rounded-full border-[1.5px] border-ink bg-white">
          <picture>
            <source srcSet="/assets/images/assistant_bot.webp" type="image/webp" />
            <img
              src="/assets/images/assistant_bot.png"
              alt={t('assistantTitle')}
              width={46}
              height={46}
              decoding="async"
              className="h-full w-full object-cover"
            />
          </picture>
        </div>
        <div className="min-w-0 flex-1 text-start">
          <h1 className="truncate text-[16px] font-bold leading-snug text-ink">
            {t('assistantTitle')}
          </h1>
          <div className="flex items-center gap-1.5">
            <span aria-hidden="true" className="h-2.5 w-2.5 rounded-full bg-ok-green" />
            <span className="text-[13px] text-slate-600">{t('assistantReady')}</span>
          </div>
        </div>
        <button
          type="button"
          onClick={() => setDrawerOpen(true)}
          aria-label={isRtl ? 'سجل المحادثات' : 'History menu'}
          className="press-scale flex h-11 w-11 items-center justify-center rounded-[12px] bg-slate-100 text-primary transition-colors hover:bg-blue-50 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-primary"
        >
          <Menu size={20} aria-hidden="true" />
        </button>
        <button
          type="button"
          onClick={onBack}
          aria-label={isRtl ? 'رجوع' : 'Back'}
          className="press-scale flex h-11 w-11 items-center justify-center rounded-[12px] bg-slate-100 text-primary transition-colors hover:bg-blue-50 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-primary"
        >
          {isRtl ? (
            <ChevronRight size={22} aria-hidden="true" />
          ) : (
            <ChevronLeft size={22} aria-hidden="true" />
          )}
        </button>
      </header>

      {/* Messages */}
      <div
        role="log"
        aria-live="polite"
        aria-relevant="additions"
        className="flex-1 overflow-y-auto px-3.5 pb-2 pt-3.5"
      >
        {entries.map((e) => {
          if (e.kind === 'text') {
            return (
              <div
                key={e.id}
                className={`anim-fade-slide mb-3.5 flex ${
                  e.fromUser ? 'justify-end' : 'justify-start'
                }`}
              >
                <div
                  className={`max-w-[78%] px-4 pb-2 pt-3 text-white shadow-sm ${
                    e.fromUser
                      ? 'rounded-b-[12px] rounded-ss-[12px] rounded-se-[4px] bg-primary'
                      : 'rounded-b-[12px] rounded-ss-[4px] rounded-se-[12px] bg-chat-teal'
                  }`}
                >
                  <p className="text-start text-[14px] leading-[24px]">{e.text}</p>
                  <p className="mt-0.5 text-end text-[12px] text-white/90">
                    {fmtTime(e.at)}
                  </p>
                </div>
              </div>
            );
          }

          const d = e.diagnosis;
          const st = getSevStyle(d.severity);
          const sevLabel =
            d.severity === Severity.simple
              ? t('severitySimple')
              : d.severity === Severity.complex
                ? t('severityComplex')
                : t('severityDanger');

          return (
            <div key={e.id} className="anim-fade-slide mb-4">
              {/* Severity Chip */}
              <div className="mb-3 flex justify-start">
                <div
                  style={{
                    backgroundColor: st.chipBg,
                    borderColor: st.chipBorder,
                  }}
                  className="inline-flex max-w-full items-center gap-2 rounded-full border px-3 py-1.5"
                >
                  <span
                    style={{ backgroundColor: st.iconBg }}
                    className="flex h-5 w-5 shrink-0 items-center justify-center rounded-full text-white"
                  >
                    {d.severity === Severity.simple ? (
                      <ShieldCheck size={13} aria-hidden="true" />
                    ) : (
                      <AlertTriangle size={13} aria-hidden="true" />
                    )}
                  </span>
                  <span
                    style={{ color: st.label }}
                    className="shrink-0 text-[12px] font-bold"
                  >
                    {t('severityPrefix')}
                  </span>
                  <span
                    style={{ backgroundColor: st.pillBg, color: st.pillText }}
                    className="rounded-full px-2.5 py-0.5 text-[12px] font-bold"
                  >
                    {sevLabel}
                  </span>
                </div>
              </div>

              {/* Diagnosis Card */}
              <div
                style={{ boxShadow: AppShadows.cardElevated }}
                className="rounded-b-[16px] rounded-ss-[16px] rounded-se-[4px] border border-slate-200/80 bg-chat-teal p-4"
              >
                <div className="flex items-center gap-2">
                  <div
                    style={{ backgroundColor: st.cardIconBg, color: st.cardIconFg }}
                    className="flex h-7 w-7 shrink-0 items-center justify-center rounded-[8px]"
                  >
                    {d.severity === Severity.simple ? (
                      <Wrench size={16} aria-hidden="true" />
                    ) : (
                      <AlertTriangle size={16} aria-hidden="true" />
                    )}
                  </div>
                  <h2 className="text-start text-[14.5px] font-bold leading-snug text-white">
                    {d.heading}
                  </h2>
                </div>

                <div className="my-3 h-px bg-white/25" />

                <div className="space-y-3">
                  {d.steps.map((stepText, idx) => (
                    <div key={idx} className="flex items-start gap-2.5 text-start">
                      <span
                        style={{
                          backgroundColor: st.badgeBg,
                          borderColor: st.badgeBorder,
                          color: st.badgeText,
                        }}
                        className="flex h-6 w-6 shrink-0 items-center justify-center rounded-full border text-[12px] font-bold"
                      >
                        {toDigits(idx + 1)}
                      </span>
                      <p className="text-[13px] leading-[20px] text-white">{stepText}</p>
                    </div>
                  ))}
                </div>

                {d.severity === Severity.simple ? (
                  <>
                    <div className="my-3 h-px bg-white/25" />
                    <div className="flex items-start gap-2 text-start">
                      <Info size={16} className="mt-0.5 shrink-0 text-[#FCD34D]" aria-hidden="true" />
                      <p className="text-[12.5px] leading-[20px] text-white">{d.note}</p>
                    </div>
                  </>
                ) : (
                  <div
                    style={{
                      backgroundColor: st.warnBg,
                      borderColor: st.warnBorder,
                    }}
                    className="mt-3 flex items-start gap-2 rounded-[12px] border p-2.5 text-start"
                  >
                    <AlertTriangle
                      size={16}
                      style={{ color: st.warnIcon }}
                      className="mt-0.5 shrink-0"
                      aria-hidden="true"
                    />
                    <p
                      style={{ color: st.warnText }}
                      className="text-[12px] font-bold leading-[19px]"
                    >
                      {d.note}
                    </p>
                  </div>
                )}
              </div>

              <p className="mt-3 text-center text-[13.5px] font-bold text-slate-600">
                {d.severity === Severity.simple
                  ? t('assistantResultQuestion')
                  : t('recommendedStep')}
              </p>

              {/* Actions by severity */}
              <div className="mt-2.5 grid grid-cols-2 gap-2">
                {d.severity === Severity.simple && (
                  <>
                    <button
                      type="button"
                      onClick={handleResolved}
                      className="press-scale flex min-h-[46px] items-center justify-center gap-1.5 rounded-[12px] bg-ok-green px-2.5 text-[14px] font-bold text-white focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-ok-green"
                    >
                      <Check size={17} aria-hidden="true" />
                      <span className="truncate">{t('actionResolved')}</span>
                    </button>
                    <button
                      type="button"
                      onClick={onOpenReport}
                      className="press-scale flex min-h-[46px] items-center justify-center gap-1.5 rounded-[12px] border border-primary bg-white px-2.5 text-[14px] font-bold text-primary focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-primary"
                    >
                      <FileText size={17} aria-hidden="true" />
                      <span className="truncate">{t('actionPrepareReport')}</span>
                    </button>
                  </>
                )}

                {d.severity === Severity.complex && (
                  <>
                    <button
                      type="button"
                      onClick={onOpenTechnicians}
                      className="press-scale flex min-h-[46px] items-center justify-center gap-1.5 rounded-[12px] bg-indigo px-2.5 text-[14px] font-bold text-white focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-indigo"
                    >
                      <Phone size={17} aria-hidden="true" />
                      <span className="truncate">{t('actionRequestTechNow')}</span>
                    </button>
                    <button
                      type="button"
                      onClick={onOpenReport}
                      className="press-scale flex min-h-[46px] items-center justify-center gap-1.5 rounded-[12px] border border-primary bg-white px-2.5 text-[14px] font-bold text-primary focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-primary"
                    >
                      <FileText size={17} aria-hidden="true" />
                      <span className="truncate">{t('actionPrepareFullReport')}</span>
                    </button>
                  </>
                )}

                {d.severity === Severity.danger && (
                  <>
                    <button
                      type="button"
                      onClick={onOpenTechnicians}
                      className="press-scale flex min-h-[46px] items-center justify-center gap-1.5 rounded-[12px] bg-danger px-2.5 text-[14px] font-bold text-white focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-danger"
                    >
                      <Phone size={17} aria-hidden="true" />
                      <span className="truncate">{t('actionEmergencyTech')}</span>
                    </button>
                    <button
                      type="button"
                      onClick={() => {
                        const ok = dial(civilDefenseNumber);
                        if (!ok) {
                          showMsg(
                            t('civilDefenseDialFailed', { number: civilDefenseNumber }),
                          );
                        }
                      }}
                      className="press-scale flex min-h-[46px] items-center justify-center gap-1.5 rounded-[12px] border border-danger bg-white px-2.5 text-[14px] font-bold text-danger focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-danger"
                    >
                      <Flame size={17} aria-hidden="true" />
                      <span className="truncate">{t('actionCivilDefense')}</span>
                    </button>
                  </>
                )}
              </div>
            </div>
          );
        })}

        {typing && (
          <div className="mb-3 flex justify-start" aria-label={t('loading')}>
            <div className="flex items-center gap-1.5 rounded-[14px] bg-chat-teal px-4 py-3.5">
              {[0, 1, 2].map((i) => (
                <span
                  key={i}
                  className="h-2 w-2 rounded-full bg-white"
                  style={{
                    animation: `typingWave 1s ease-in-out ${i * 0.16}s infinite`,
                  }}
                />
              ))}
            </div>
          </div>
        )}
        <div ref={endRef} />
      </div>

      {/* Isolated composer — typing never re-renders the message list */}
      <ChatComposer
        variant="assistant"
        showMic
        disabled={typing}
        placeholder={t('assistantInputHint')}
        sendLabel={isRtl ? 'إرسال' : 'Send'}
        onSend={send}
        onCameraClick={handleCameraUnavailable}
        onMicClick={handleMicUnavailable}
      />

      {/* History Drawer */}
      {drawerOpen && (
        <div className="fixed inset-0 z-50 flex">
          <button
            type="button"
            tabIndex={-1}
            aria-label={isRtl ? 'إغلاق القائمة' : 'Close menu'}
            onClick={() => setDrawerOpen(false)}
            className="fixed inset-0 bg-black/40"
          />
          <aside
            ref={drawerRef}
            role="dialog"
            aria-modal="true"
            aria-labelledby={drawerTitleId}
            tabIndex={-1}
            className="anim-drawer-start relative z-10 flex h-full w-[300px] max-w-[85vw] flex-col border-e border-line bg-white shadow-2xl focus:outline-none"
          >
            <div className="flex items-center gap-2 px-3 pb-1 pt-3">
              <Sparkles size={20} color={AppColors.primary} aria-hidden="true" />
              <h2 id={drawerTitleId} className="text-[17px] font-extrabold text-ink">
                {t('assistantTitle')}
              </h2>
              <div className="flex-1" />
              <button
                type="button"
                aria-label={isRtl ? 'بحث في المحادثات' : 'Search chats'}
                onClick={() => showMsg(t('comingSoonSearchChats'))}
                className="flex h-11 w-11 items-center justify-center rounded-full text-slate-600 hover:bg-slate-100 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-primary"
              >
                <Search size={19} aria-hidden="true" />
              </button>
              <button
                type="button"
                aria-label={isRtl ? 'إغلاق القائمة' : 'Close menu'}
                onClick={() => setDrawerOpen(false)}
                className="flex h-11 w-11 items-center justify-center rounded-full text-slate-600 hover:bg-slate-100 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-primary"
              >
                <X size={19} aria-hidden="true" />
              </button>
            </div>

            <div className="px-4 pb-3 pt-2">
              <PrimaryButton
                label={t('newChat')}
                icon={<Edit size={18} aria-hidden="true" />}
                onClick={newChat}
              />
            </div>

            <div className="flex-1 overflow-y-auto px-4 pb-4 text-start">
              {historyGroups.map((g) => (
                <div key={g.title} className="mb-3">
                  <p className="mb-2 mt-2 text-[13px] font-bold text-ink">{g.title}</p>
                  <div className="space-y-2">
                    {g.items.map((item, idx) => (
                      <button
                        key={idx}
                        type="button"
                        onClick={() => showMsg(t('comingSoonOpenChat'))}
                        className="press-scale flex min-h-[46px] w-full items-center gap-2 rounded-[12px] border border-line px-3 py-2.5 text-start transition-colors hover:bg-slate-50 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-primary"
                      >
                        <MessageSquare size={16} color={AppColors.navy} aria-hidden="true" />
                        <span className="flex-1 truncate text-[13.5px] text-ink">
                          {item.title}
                        </span>
                        <span className="text-[12px] text-slate-600">{item.time}</span>
                      </button>
                    ))}
                  </div>
                </div>
              ))}
            </div>
          </aside>
        </div>
      )}
    </div>
  );
};
