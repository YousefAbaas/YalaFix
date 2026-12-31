import React, { useId } from 'react';
import { Check } from 'lucide-react';
import { type I18nHelpers, type LocalePreference, useI18n } from '../i18n';
import { AppColors } from '../theme';
import { useDialogA11y } from './useDialogA11y';

export function languageLabel(i18n: I18nHelpers, pref: LocalePreference): string {
  if (pref === 'ar') return i18n.t('languageArabic');
  if (pref === 'en') return i18n.t('languageEnglish');
  return i18n.t('languageSystem');
}

export const LanguageSheet: React.FC<{ open: boolean; onClose: () => void }> = ({
  open,
  onClose,
}) => {
  const { t, preference, setPreference } = useI18n();
  const titleId = useId();
  const dialogRef = useDialogA11y<HTMLDivElement>(open, onClose);
  if (!open) return null;

  const options: { label: string; value: LocalePreference }[] = [
    { label: t('languageSystem'), value: null },
    { label: t('languageArabic'), value: 'ar' },
    { label: t('languageEnglish'), value: 'en' },
  ];

  return (
    <div className="fixed inset-0 z-50 flex items-end justify-center">
      <button
        type="button"
        tabIndex={-1}
        aria-label={t('dialogCancel')}
        onClick={onClose}
        className="fixed inset-0 bg-black/40"
      />
      <div
        ref={dialogRef}
        role="dialog"
        aria-modal="true"
        aria-labelledby={titleId}
        tabIndex={-1}
        className="anim-sheet relative z-10 w-full max-w-[430px] rounded-t-[24px] bg-white pb-5 pt-2 shadow-2xl focus:outline-none"
      >
        <div aria-hidden="true" className="mx-auto mb-3 h-1 w-10 rounded-full bg-dot-off" />
        <h2
          id={titleId}
          className="px-5 pb-2 text-start text-[18px] font-extrabold text-ink"
        >
          {t('languageTitle')}
        </h2>
        <div role="radiogroup" aria-labelledby={titleId}>
          {options.map((opt) => {
            const selected = preference === opt.value;
            return (
              <button
                key={opt.value ?? 'system'}
                type="button"
                role="radio"
                aria-checked={selected}
                onClick={() => {
                  setPreference(opt.value);
                  onClose();
                }}
                className="flex min-h-[48px] w-full items-center justify-between px-5 py-3 text-start transition-colors hover:bg-action-subtle focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-inset focus-visible:ring-primary"
              >
                <span
                  className={`text-[15px] ${
                    selected ? 'font-extrabold text-ink' : 'font-medium text-ink-soft'
                  }`}
                >
                  {opt.label}
                </span>
                {selected && <Check size={20} color={AppColors.primary} aria-hidden="true" />}
              </button>
            );
          })}
        </div>
      </div>
    </div>
  );
};
