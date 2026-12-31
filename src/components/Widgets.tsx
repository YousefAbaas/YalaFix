import React, { useId, useState } from 'react';
import {
  AlertCircle,
  ArrowLeft,
  ArrowRight,
  Check,
  Eye,
  EyeOff,
  Wrench,
} from 'lucide-react';
import { useI18n } from '../i18n';
import { AppColors, AppShadows } from '../theme';
import { AppLoader, GearMark } from './GearMark';

export const AppLogo: React.FC<{ height?: number; className?: string }> = ({
  height = 90,
  className = '',
}) => (
  <picture>
    <source srcSet="/assets/images/logo.webp" type="image/webp" />
    <img
      src="/assets/images/logo.png"
      alt="YalaFix"
      decoding="async"
      style={{ height }}
      className={`w-auto object-contain ${className}`}
    />
  </picture>
);

export const BrandWatermark: React.FC = () => (
  <div
    aria-hidden="true"
    className="pointer-events-none absolute inset-0 flex items-center justify-center overflow-hidden"
  >
    <picture className="w-[98%] max-w-[420px] translate-y-[3%]">
      <source srcSet="/assets/images/logo_watermark.webp" type="image/webp" />
      <img
        src="/assets/images/logo_watermark.png"
        alt=""
        decoding="async"
        className="w-full object-contain opacity-[0.08]"
      />
    </picture>
  </div>
);

export const BlueprintBackground: React.FC = () => (
  <div aria-hidden="true" className="pointer-events-none absolute inset-0 overflow-hidden">
    <div className="blueprint-dots absolute inset-0" />
    <div className="absolute -top-16 -end-16 opacity-[0.05]">
      <GearMark size={220} color={AppColors.primary} />
    </div>
    <div className="absolute -bottom-[90px] -start-[70px] opacity-[0.04]">
      <GearMark size={260} color={AppColors.primary} />
    </div>
  </div>
);

export const EmptyState: React.FC<{ message: string; compact?: boolean }> = ({
  message,
  compact = false,
}) => {
  const art = compact ? 72 : 120;
  return (
    <div className="flex flex-col items-center justify-center text-center">
      <div
        className="relative flex items-center justify-center"
        style={{ width: art, height: art }}
      >
        <div className="opacity-10">
          <GearMark size={art} color={AppColors.primary} />
        </div>
        <Wrench
          size={art * 0.4}
          color={AppColors.primary}
          className="absolute"
          strokeWidth={2}
          aria-hidden="true"
        />
      </div>
      <p
        className={`text-slate-600 ${compact ? 'mt-1.5 text-[14px]' : 'mt-3.5 text-[15px]'}`}
      >
        {message}
      </p>
    </div>
  );
};

export const GoogleGlyph: React.FC<{ size?: number }> = ({ size = 22 }) => (
  <picture>
    <source srcSet="/assets/images/google_g.webp" type="image/webp" />
    <img
      src="/assets/images/google_g.png"
      alt=""
      aria-hidden="true"
      width={size}
      height={size}
      decoding="async"
      className="shrink-0 object-contain"
    />
  </picture>
);

export const TechAvatar: React.FC<{ size?: number; online?: boolean }> = React.memo(
  ({ size = 48, online }) => (
    <div className="relative shrink-0" style={{ width: size, height: size }}>
      <div
        className="flex items-center justify-center overflow-hidden rounded-full bg-field"
        style={{ width: size, height: size }}
      >
        <Wrench
          size={size * 0.45}
          color={AppColors.primary}
          strokeWidth={1.9}
          aria-hidden="true"
        />
      </div>
      {online !== undefined && (
        <span
          aria-hidden="true"
          className="absolute bottom-0 end-0 rounded-full border-[1.5px] border-white"
          style={{
            width: size * 0.26,
            height: size * 0.26,
            backgroundColor: online ? AppColors.okGreen : AppColors.dotOff,
          }}
        />
      )}
    </div>
  ),
);
TechAvatar.displayName = 'TechAvatar';

export const PrimaryButton: React.FC<{
  label: string;
  onClick?: () => void;
  loading?: boolean;
  disabled?: boolean;
  color?: string;
  icon?: React.ReactNode;
  type?: 'button' | 'submit';
  className?: string;
}> = ({
  label,
  onClick,
  loading = false,
  disabled = false,
  color = AppColors.primary,
  icon,
  type = 'button',
  className = '',
}) => (
  <button
    type={type}
    disabled={loading || disabled}
    onClick={onClick}
    style={{ backgroundColor: color, boxShadow: AppShadows.primaryBtn }}
    className={`press-scale flex h-[50px] w-full items-center justify-center gap-2 rounded-[12px] px-4 text-[16px] font-bold text-white transition-opacity focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-primary focus-visible:ring-offset-2 disabled:opacity-75 ${className}`}
  >
    {loading ? (
      <AppLoader size={24} color="#FFFFFF" />
    ) : (
      <>
        {icon}
        <span>{label}</span>
      </>
    )}
  </button>
);

export const SecondaryButton: React.FC<{
  label: string;
  onClick?: () => void;
  disabled?: boolean;
  icon?: React.ReactNode;
  className?: string;
}> = ({ label, onClick, disabled = false, icon, className = '' }) => (
  <button
    type="button"
    disabled={disabled}
    onClick={onClick}
    className={`press-scale flex h-[50px] w-full items-center justify-center gap-2.5 rounded-[12px] border border-primary bg-action-subtle px-4 text-[16px] font-bold text-primary-hover transition-colors hover:bg-blue-100/70 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-primary focus-visible:ring-offset-2 disabled:opacity-50 ${className}`}
  >
    {icon}
    <span className="truncate">{label}</span>
  </button>
);

export const AppField: React.FC<{
  label: string;
  hint: string;
  value: string;
  onChange: (value: string) => void;
  obscure?: boolean;
  error?: string | null;
  type?: string;
  fillColor?: string;
  autoComplete?: string;
  name?: string;
  onKeyDown?: React.KeyboardEventHandler<HTMLInputElement>;
}> = ({
  label,
  hint,
  value,
  onChange,
  obscure = false,
  error = null,
  type = 'text',
  fillColor = AppColors.field,
  autoComplete,
  name,
  onKeyDown,
}) => {
  const { isRtl } = useI18n();
  const fieldId = useId();
  const errorId = `${fieldId}-error`;
  const [hidden, setHidden] = useState(obscure);
  const inputType = obscure ? (hidden ? 'password' : 'text') : type;
  const toggleLabel = hidden
    ? isRtl
      ? 'إظهار كلمة المرور'
      : 'Show password'
    : isRtl
      ? 'إخفاء كلمة المرور'
      : 'Hide password';

  return (
    <div className="mb-[14px] w-full text-start">
      <label
        htmlFor={fieldId}
        className="mb-1 block text-[14px] font-bold leading-[24px] text-primary"
      >
        {label}
      </label>
      <div className="relative">
        <input
          id={fieldId}
          name={name}
          type={inputType}
          value={value}
          onChange={(e) => onChange(e.target.value)}
          onKeyDown={onKeyDown}
          placeholder={hint}
          autoComplete={autoComplete}
          aria-invalid={Boolean(error)}
          aria-describedby={error ? errorId : undefined}
          style={{
            backgroundColor: error ? AppColors.errorBg : fillColor,
          }}
          className={`min-h-[46px] w-full rounded-[12px] px-3 py-2.5 text-[14px] text-ink placeholder:text-[13px] placeholder:font-medium placeholder:text-slate-600 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-primary ${
            obscure ? 'pe-12' : ''
          } ${error ? 'border border-err' : 'border border-transparent'}`}
        />
        {obscure && (
          <button
            type="button"
            onClick={() => setHidden((h) => !h)}
            aria-label={toggleLabel}
            aria-pressed={!hidden}
            className="absolute inset-y-0 end-0 flex w-11 items-center justify-center rounded-e-[12px] text-ink hover:bg-black/5 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-inset focus-visible:ring-primary"
          >
            {hidden ? <Eye size={19} aria-hidden="true" /> : <EyeOff size={19} aria-hidden="true" />}
          </button>
        )}
      </div>
      {error && (
        <p id={errorId} role="alert" className="mt-1 text-[12px] font-medium text-err">
          {error}
        </p>
      )}
    </div>
  );
};

export const StepDots: React.FC<{ current: number; total?: number }> = ({
  current,
  total = 3,
}) => (
  <div className="inline-flex items-center" aria-hidden="true">
    {Array.from({ length: total }).map((_, i) => (
      <React.Fragment key={i}>
        {i > 0 && <span className="h-[1.5px] w-2.5 bg-dot-off" />}
        <span
          className="h-3.5 w-3.5 rounded-full transition-colors duration-200"
          style={{
            backgroundColor: i === current ? AppColors.navy : AppColors.dotOff,
          }}
        />
      </React.Fragment>
    ))}
  </div>
);

export const AuthScaffold: React.FC<{
  title: string;
  children: React.ReactNode;
  bottom: React.ReactNode;
  compact?: boolean;
  showWatermark?: boolean;
  onBack?: () => void;
  backLabel?: string;
}> = ({
  title,
  children,
  bottom,
  compact = false,
  showWatermark = true,
  onBack,
  backLabel,
}) => {
  const { isRtl } = useI18n();
  const resolvedBackLabel = backLabel ?? (isRtl ? 'رجوع' : 'Back');

  return (
    <div className="relative flex min-h-dvh flex-1 flex-col bg-white">
      {showWatermark && <BrandWatermark />}
      {onBack && (
        <button
          type="button"
          onClick={onBack}
          aria-label={resolvedBackLabel}
          className="absolute start-3 top-3 z-20 flex h-11 w-11 items-center justify-center rounded-full text-navy transition-colors hover:bg-black/5 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-primary"
        >
          {isRtl ? (
            <ArrowRight size={22} aria-hidden="true" />
          ) : (
            <ArrowLeft size={22} aria-hidden="true" />
          )}
        </button>
      )}
      <div className="relative z-10 flex flex-1 flex-col px-6 pb-4 pt-2">
        <div className="flex h-[133px] shrink-0 items-center justify-center">
          <AppLogo height={109} />
        </div>
        <h1 className="mt-4 text-center text-[24px] font-bold leading-[38px] text-navy">
          {title}
        </h1>
        {compact ? (
          <div className="mt-7 flex-1 overflow-y-auto pb-6">
            {children}
            <div className="mt-6">{bottom}</div>
          </div>
        ) : (
          <>
            <div className="mt-7 flex-1 overflow-y-auto">{children}</div>
            <div className="mt-3 shrink-0 pb-2">{bottom}</div>
          </>
        )}
      </div>
    </div>
  );
};

export const AuthAlert: React.FC<{ message: string }> = ({ message }) => (
  <div
    role="alert"
    aria-live="polite"
    className="anim-alert-drop mt-3 flex items-start gap-2.5 rounded-[12px] border border-[#FECACA] bg-[#FEF2F2] px-3.5 py-3 text-start"
  >
    <AlertCircle size={20} className="mt-0.5 shrink-0 text-[#B91C1C]" aria-hidden="true" />
    <p className="text-[13.5px] leading-[1.45] text-[#7F1D1D]">{message}</p>
  </div>
);

export const Pill: React.FC<{
  text: string;
  icon?: React.ReactNode;
  fg: string;
  bg: string;
  fontSize?: number;
}> = ({ text, icon, fg, bg, fontSize = 12 }) => (
  <span
    style={{ color: fg, backgroundColor: bg, fontSize: Math.max(fontSize, 12) }}
    className="inline-flex items-center gap-1 rounded-full px-2.5 py-[5px] font-semibold leading-none"
  >
    {icon}
    <span>{text}</span>
  </span>
);

export const InfoCard: React.FC<{
  children: React.ReactNode;
  className?: string;
  borderColor?: string;
}> = ({ children, className = '', borderColor = AppColors.line }) => (
  <div
    style={{
      borderColor,
      boxShadow: AppShadows.card,
    }}
    className={`w-full rounded-[16px] border bg-white p-4 ${className}`}
  >
    {children}
  </div>
);

export const AppTopBar: React.FC<{
  title: string;
  badge?: number;
  showBack?: boolean;
  onBack?: () => void;
}> = ({ title, badge = 0, showBack = true, onBack }) => {
  const { isRtl } = useI18n();
  return (
    <header className="flex shrink-0 items-center gap-1.5 px-2 pb-1.5 pt-2">
      {showBack ? (
        <button
          type="button"
          onClick={onBack}
          aria-label={isRtl ? 'رجوع' : 'Back'}
          className="flex h-11 w-11 items-center justify-center rounded-full text-navy transition-colors hover:bg-black/5 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-primary"
        >
          {isRtl ? (
            <ArrowRight size={22} aria-hidden="true" />
          ) : (
            <ArrowLeft size={22} aria-hidden="true" />
          )}
        </button>
      ) : (
        <div className="w-3" />
      )}
      <h1 className="text-[18px] font-extrabold text-ink">{title}</h1>
      {badge > 0 && (
        <span className="ms-1 flex h-[22px] min-w-[22px] items-center justify-center rounded-full bg-indigo px-1.5 text-[12px] font-bold text-white">
          {badge}
        </span>
      )}
    </header>
  );
};

export const SuccessBadge: React.FC = () => (
  <div
    aria-hidden="true"
    className="anim-pop-in flex h-16 w-16 items-center justify-center rounded-full bg-success-bg"
  >
    <div className="flex h-11 w-11 items-center justify-center rounded-full bg-ok-green text-white">
      <Check size={26} strokeWidth={3} />
    </div>
  </div>
);
