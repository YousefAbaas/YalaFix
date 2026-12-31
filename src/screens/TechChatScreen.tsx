import React, { useCallback, useEffect, useRef, useState } from 'react';
import { ArrowLeft, ArrowRight, FileText, Phone } from 'lucide-react';
import { sanitizeChatText } from '../core/textSanitizer';
import { type Technician } from '../data/models';
import { useI18n } from '../i18n';
import { AppShadows } from '../theme';
import { useToast } from '../components/Toast';
import { ChatComposer } from '../components/ChatComposer';
import { TechAvatar } from '../components/Widgets';

interface ChatMsg {
  id: number;
  text: string;
  mine: boolean;
  time: string;
}

export const TechChatScreen: React.FC<{
  tech: Technician;
  reportId?: string;
  onBack: () => void;
}> = ({ tech, reportId, onBack }) => {
  const { t, isRtl, locale } = useI18n();
  const { showMsg } = useToast();
  const nextIdRef = useRef(4);
  const endRef = useRef<HTMLDivElement | null>(null);

  const [msgs, setMsgs] = useState<ChatMsg[]>(() => [
    { id: 1, text: t('sampleChatMsg1'), mine: false, time: t('sampleTime1145') },
    { id: 2, text: t('sampleChatMsg2'), mine: true, time: t('sampleTime1146') },
    { id: 3, text: t('sampleChatMsg3'), mine: false, time: t('sampleTime1146') },
  ]);

  useEffect(() => {
    const prefersReduced =
      typeof window !== 'undefined' &&
      window.matchMedia?.('(prefers-reduced-motion: reduce)').matches;
    endRef.current?.scrollIntoView({ behavior: prefersReduced ? 'auto' : 'smooth' });
  }, [msgs]);

  const send = useCallback(
    (rawText: string) => {
      const clean = sanitizeChatText(rawText);
      if (!clean) return;
      const nowTime = new Date().toLocaleTimeString(locale === 'ar' ? 'ar-SA' : 'en-US', {
        hour: 'numeric',
        minute: '2-digit',
      });
      setMsgs((prev) => [
        ...prev,
        { id: nextIdRef.current++, text: clean, mine: true, time: nowTime },
      ]);
    },
    [locale],
  );

  const handleCameraUnavailable = useCallback(() => {
    showMsg(
      isRtl
        ? 'إرفاق الصور غير متاح حالياً.'
        : 'Photo attachments are not available yet.',
    );
  }, [isRtl, showMsg]);

  return (
    <div className="flex h-dvh flex-col bg-surface-soft">
      <header
        className="flex shrink-0 items-center gap-2.5 rounded-b-[16px] bg-white px-3 py-2.5"
        style={{ boxShadow: AppShadows.header }}
      >
        <TechAvatar size={42} online={tech.availableNow} />
        <div className="min-w-0 flex-1 text-start">
          <h1 className="truncate text-[15px] font-extrabold text-ink">{tech.name}</h1>
          <p
            className={`text-[12px] font-medium ${
              tech.availableNow ? 'text-success' : 'text-slate-600'
            }`}
          >
            {tech.availableNow ? t('onlineNow') : t('offline')}
          </p>
        </div>
        <button
          type="button"
          onClick={() => showMsg(t('comingSoonCallTech'))}
          aria-label={isRtl ? 'الاتصال بالفني' : 'Call technician'}
          className="flex h-11 w-11 items-center justify-center rounded-full text-navy transition-colors hover:bg-black/5 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-primary"
        >
          <Phone size={20} aria-hidden="true" />
        </button>
        <button
          type="button"
          onClick={onBack}
          aria-label={isRtl ? 'رجوع' : 'Back'}
          className="flex h-11 w-11 items-center justify-center rounded-full text-navy transition-colors hover:bg-black/5 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-primary"
        >
          {isRtl ? (
            <ArrowRight size={21} aria-hidden="true" />
          ) : (
            <ArrowLeft size={21} aria-hidden="true" />
          )}
        </button>
      </header>

      <div
        role="log"
        aria-live="polite"
        aria-relevant="additions"
        className="flex-1 overflow-y-auto p-3.5"
      >
        {reportId && (
          <div className="anim-fade-slide mb-2.5 flex justify-end">
            <div className="inline-flex items-center gap-2.5 rounded-[14px] bg-chat-teal p-3 text-white shadow-sm">
              <div className="rounded-[8px] bg-white/25 p-2">
                <FileText size={20} aria-hidden="true" />
              </div>
              <div className="text-start">
                <p className="text-[13.5px] font-extrabold">{t('reportFileTitle')}</p>
                <p dir="ltr" className="text-[12px] text-white/85">
                  {reportId}.pdf • 1.4 MB
                </p>
              </div>
            </div>
          </div>
        )}

        {msgs.map((m) => (
          <div
            key={m.id}
            className={`anim-fade-slide mb-2.5 flex ${m.mine ? 'justify-end' : 'justify-start'}`}
          >
            <div
              className={`max-w-[78%] rounded-[14px] px-3.5 pb-1.5 pt-2.5 text-start ${
                m.mine ? 'bg-chat-teal text-white' : 'bg-white text-ink shadow-sm'
              }`}
            >
              <p className="text-[14px] leading-[1.55]">{m.text}</p>
              <p
                className={`mt-1 text-[12px] ${m.mine ? 'text-white/85' : 'text-slate-600'}`}
              >
                {m.time}
              </p>
            </div>
          </div>
        ))}
        <div ref={endRef} />
      </div>

      <ChatComposer
        variant="technician"
        placeholder={t('chatInputHint')}
        sendLabel={isRtl ? 'إرسال رسالة' : 'Send message'}
        onSend={send}
        onCameraClick={handleCameraUnavailable}
      />
    </div>
  );
};
