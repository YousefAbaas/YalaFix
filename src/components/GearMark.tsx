import React from 'react';
import { AppColors } from '../theme';
import { useI18n } from '../i18n';

function buildGearPath(size: number, teeth = 8): string {
  const cx = size / 2;
  const cy = size / 2;
  const r = size / 2;
  const pitch = (2 * Math.PI) / teeth;

  const pts: string[] = [];
  const pt = (angle: number, radius: number, cmd: 'M' | 'L') => {
    const x = cx + Math.cos(angle) * radius;
    const y = cy + Math.sin(angle) * radius;
    pts.push(`${cmd}${x.toFixed(2)},${y.toFixed(2)}`);
  };

  let first = true;
  const push = (angle: number, radius: number) => {
    pt(angle, radius, first ? 'M' : 'L');
    first = false;
  };

  for (let i = 0; i < teeth; i++) {
    const a = i * pitch;
    push(a - 0.3 * pitch, r * 0.7);
    push(a - 0.17 * pitch, r);
    push(a + 0.17 * pitch, r);
    push(a + 0.3 * pitch, r * 0.7);
    push(a + 0.5 * pitch, r * 0.7);
  }
  const holeR = r * 0.28;
  const hole = `M${cx + holeR},${cy} A${holeR},${holeR} 0 1,0 ${cx - holeR},${cy} A${holeR},${holeR} 0 1,0 ${cx + holeR},${cy}Z`;
  return `${pts.join(' ')} Z ${hole}`;
}

const gearPathCache = new Map<string, string>();

function getGearPath(size: number, teeth = 8): string {
  const key = `${size}:${teeth}`;
  const cached = gearPathCache.get(key);
  if (cached) return cached;
  const built = buildGearPath(size, teeth);
  gearPathCache.set(key, built);
  return built;
}

export const GearMark: React.FC<{
  size: number;
  color?: string;
  className?: string;
  spin?: boolean;
}> = React.memo(({ size, color = AppColors.primary, className = '', spin = false }) => {
  const path = getGearPath(size);
  return (
    <svg
      width={size}
      height={size}
      viewBox={`0 0 ${size} ${size}`}
      className={`${spin ? 'anim-gear' : ''} ${className}`}
      aria-hidden="true"
    >
      <path d={path} fill={color} fillRule="evenodd" />
    </svg>
  );
});
GearMark.displayName = 'GearMark';

export const AppLoader: React.FC<{ size?: number; color?: string }> = ({
  size = 28,
  color = AppColors.primary,
}) => {
  const { t } = useI18n();
  return (
    <span role="status" aria-live="polite" aria-label={t('loading')} className="inline-flex">
      <GearMark size={size} color={color} spin />
    </span>
  );
};

export const AppLoadingView: React.FC<{ size?: number; label?: string }> = ({
  size = 44,
  label,
}) => (
  <div className="flex flex-1 flex-col items-center justify-center gap-3 bg-white">
    <AppLoader size={size} />
    {label && <span className="text-[13px] text-[#6B7280]">{label}</span>}
  </div>
);
