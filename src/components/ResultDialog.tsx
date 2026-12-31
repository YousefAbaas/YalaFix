import React, { useId } from 'react';
import { PrimaryButton, SecondaryButton, SuccessBadge } from './Widgets';
import { useDialogA11y } from './useDialogA11y';

export const ResultDialog: React.FC<{
  title: string;
  subtitle: string;
  body: React.ReactNode;
  primaryLabel: string;
  primaryIcon?: React.ReactNode;
  onPrimary: () => void;
  secondaryLabel?: string;
  onSecondary?: () => void;
  onClose?: () => void;
}> = ({
  title,
  subtitle,
  body,
  primaryLabel,
  primaryIcon,
  onPrimary,
  secondaryLabel,
  onSecondary,
  onClose,
}) => {
  const titleId = useId();
  const dialogRef = useDialogA11y<HTMLDivElement>(true, onClose ?? onPrimary);

  return (
    <div className="fixed inset-0 z-50 flex items-center justify-center p-6">
      {onClose ? (
        <button
          type="button"
          tabIndex={-1}
          aria-label="Close"
          onClick={onClose}
          className="fixed inset-0 bg-black/45"
        />
      ) : (
        <div aria-hidden="true" className="fixed inset-0 bg-black/45" />
      )}
      <div
        ref={dialogRef}
        role="dialog"
        aria-modal="true"
        aria-labelledby={titleId}
        tabIndex={-1}
        className="anim-dialog relative z-10 flex w-full max-w-[382px] flex-col items-center rounded-[20px] bg-white px-[18px] pb-[18px] pt-[22px] text-center shadow-2xl focus:outline-none"
      >
        <SuccessBadge />
        <h2 id={titleId} className="mt-3 text-[19px] font-extrabold text-ink">
          {title}
        </h2>
        <p className="mt-1.5 text-[13px] leading-[1.5] text-slate-600">{subtitle}</p>
        <div className="mt-3.5 w-full">{body}</div>
        <div className="mt-4 w-full space-y-2">
          <PrimaryButton label={primaryLabel} icon={primaryIcon} onClick={onPrimary} />
          {secondaryLabel && onSecondary && (
            <SecondaryButton label={secondaryLabel} onClick={onSecondary} />
          )}
        </div>
      </div>
    </div>
  );
};
