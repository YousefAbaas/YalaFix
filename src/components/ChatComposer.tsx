import React, { useState } from 'react';
import { Camera, Mic, Send } from 'lucide-react';
import { useI18n } from '../i18n';

export const ChatComposer: React.FC<{
  placeholder: string;
  sendLabel: string;
  disabled?: boolean;
  showMic?: boolean;
  variant?: 'assistant' | 'technician';
  onSend: (rawText: string) => void;
  onCameraClick?: () => void;
  onMicClick?: () => void;
}> = React.memo(
  ({
    placeholder,
    sendLabel,
    disabled = false,
    showMic = false,
    variant = 'assistant',
    onSend,
    onCameraClick,
    onMicClick,
  }) => {
    const { isRtl } = useI18n();
    const [input, setInput] = useState('');

    const handleSubmit = (e: React.FormEvent) => {
      e.preventDefault();
      if (disabled || !input.trim()) return;
      onSend(input);
      setInput('');
    };

    const cameraLabel = isRtl ? 'إرفاق صورة (غير متاح حالياً)' : 'Attach photo (coming soon)';
    const micLabel = isRtl ? 'تسجيل رسالة صوتية (غير متاح حالياً)' : 'Voice note (coming soon)';

    if (variant === 'technician') {
      return (
        <form
          onSubmit={handleSubmit}
          className="flex shrink-0 items-center gap-2 border-t border-line/80 bg-white px-3 py-2.5"
        >
          <div className="flex min-h-[46px] flex-1 items-center gap-1 rounded-[24px] bg-field pe-2 ps-1.5">
            {onCameraClick && (
              <button
                type="button"
                onClick={onCameraClick}
                aria-label={cameraLabel}
                className="flex h-10 w-10 shrink-0 items-center justify-center rounded-full text-slate-600 transition-colors hover:bg-black/5 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-primary"
              >
                <Camera size={20} aria-hidden="true" />
              </button>
            )}
            <input
              type="text"
              disabled={disabled}
              value={input}
              onChange={(e) => setInput(e.target.value)}
              placeholder={placeholder}
              aria-label={placeholder}
              className="min-w-0 flex-1 bg-transparent px-1.5 py-2 text-[14px] text-ink placeholder:text-[13px] placeholder:text-slate-500 focus:outline-none"
            />
          </div>
          <button
            type="submit"
            disabled={disabled || !input.trim()}
            aria-label={sendLabel}
            className="press-scale flex h-[46px] w-[46px] shrink-0 items-center justify-center rounded-full bg-primary text-white transition-colors hover:bg-primary-hover focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-primary focus-visible:ring-offset-2 disabled:opacity-45"
          >
            <Send
              size={19}
              className={isRtl ? '-scale-x-100' : undefined}
              aria-hidden="true"
            />
          </button>
        </form>
      );
    }

    return (
      <form
        onSubmit={handleSubmit}
        className="shrink-0 border-t border-line/90 bg-white/95 px-3.5 py-3"
      >
        <div className="flex items-center gap-1 rounded-full border border-slate-200 bg-slate-100 p-1">
          {onCameraClick && (
            <button
              type="button"
              onClick={onCameraClick}
              aria-label={cameraLabel}
              className="flex h-10 w-10 shrink-0 items-center justify-center rounded-full text-slate-600 transition-colors hover:bg-white focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-primary"
            >
              <Camera size={19} aria-hidden="true" />
            </button>
          )}
          {showMic && onMicClick && (
            <button
              type="button"
              onClick={onMicClick}
              aria-label={micLabel}
              className="flex h-10 w-10 shrink-0 items-center justify-center rounded-full text-slate-600 transition-colors hover:bg-white focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-primary"
            >
              <Mic size={19} aria-hidden="true" />
            </button>
          )}
          <input
            type="text"
            disabled={disabled}
            value={input}
            onChange={(e) => setInput(e.target.value)}
            placeholder={placeholder}
            aria-label={placeholder}
            className="min-w-0 flex-1 bg-transparent px-1.5 py-2 text-[14px] text-ink placeholder:text-[13px] placeholder:text-slate-500 focus:outline-none"
          />
          <button
            type="submit"
            disabled={disabled || !input.trim()}
            aria-label={sendLabel}
            className="press-scale flex h-11 w-11 shrink-0 items-center justify-center rounded-full bg-primary text-white transition-colors hover:bg-primary-hover focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-primary disabled:opacity-45"
          >
            <Send
              size={18}
              className={isRtl ? '-scale-x-100' : undefined}
              aria-hidden="true"
            />
          </button>
        </div>
      </form>
    );
  },
);
ChatComposer.displayName = 'ChatComposer';
