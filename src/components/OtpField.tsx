import React, { useId, useRef, useState } from 'react';
import { useI18n } from '../i18n';
import { AppColors } from '../theme';

export const OtpField: React.FC<{
  value: string;
  onChange: (val: string) => void;
  error?: string | null;
}> = ({ value, onChange, error = null }) => {
  const { isRtl } = useI18n();
  const inputRef = useRef<HTMLInputElement | null>(null);
  const errorId = useId();
  const [focused, setFocused] = useState(false);

  return (
    <div className="w-full">
      <div
        dir="ltr"
        className={`relative flex cursor-text items-center justify-between gap-2 rounded-[12px] p-1 transition-shadow ${
          focused ? 'ring-2 ring-primary/35' : ''
        }`}
      >
        {Array.from({ length: 6 }).map((_, i) => {
          const char = value[i] ?? '';
          const isCurrent = focused && i === value.length;
          const active = isCurrent || i < value.length;
          const borderColor = error
            ? AppColors.error
            : active
              ? AppColors.primary
              : AppColors.lineStrong;
          return (
            <div
              key={i}
              aria-hidden="true"
              style={{
                borderColor,
                borderWidth: isCurrent ? 2 : 1.5,
              }}
              className="flex h-[54px] flex-1 items-center justify-center rounded-[12px] border bg-white text-[20px] font-bold text-ink transition-colors"
            >
              {char || (isCurrent ? <span className="h-5 w-0.5 animate-pulse bg-primary" /> : '')}
            </div>
          );
        })}
        <input
          ref={inputRef}
          type="text"
          inputMode="numeric"
          autoComplete="one-time-code"
          maxLength={6}
          value={value}
          onFocus={() => setFocused(true)}
          onBlur={() => setFocused(false)}
          aria-invalid={Boolean(error)}
          aria-describedby={error ? errorId : undefined}
          onChange={(e) => {
            const digits = e.target.value.replace(/\D/g, '').slice(0, 6);
            onChange(digits);
          }}
          className="absolute inset-0 h-full w-full cursor-text opacity-0"
          aria-label={isRtl ? 'رمز التحقق من 6 أرقام' : '6-digit verification code'}
        />
      </div>
      {error && (
        <p id={errorId} role="alert" className="mt-2 text-start text-[12px] font-medium text-err">
          {error}
        </p>
      )}
    </div>
  );
};
