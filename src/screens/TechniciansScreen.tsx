import React, { useMemo, useState } from 'react';
import {
  BadgeCheck,
  CheckCircle2,
  Clock,
  Navigation,
  Search,
  Star,
} from 'lucide-react';
import { TechCategory, type Technician } from '../data/models';
import { getSampleData, techCategoryLabel } from '../data/sampleData';
import { useI18n } from '../i18n';
import { AppColors, AppShadows } from '../theme';
import { AppTopBar, TechAvatar } from '../components/Widgets';

const CATEGORIES: (TechCategory | null)[] = [
  null,
  TechCategory.ac,
  TechCategory.plumbing,
  TechCategory.electrical,
  TechCategory.electronics,
];

export const TechniciansScreen: React.FC<{
  onBack: () => void;
  onSelectTechnician: (tech: Technician) => void;
}> = ({ onBack, onSelectTechnician }) => {
  const i18n = useI18n();
  const { t } = i18n;
  const [query, setQuery] = useState('');
  const [category, setCategory] = useState<TechCategory | null>(null);

  const visible = useMemo(() => {
    const q = query.trim().toLowerCase();
    return getSampleData(i18n).technicians.filter((tech) => {
      const okCat = category === null || tech.category === category;
      const okQuery =
        !q ||
        tech.specialty.toLowerCase().includes(q) ||
        techCategoryLabel(tech.category, i18n).toLowerCase().includes(q) ||
        tech.tags.some((tag) => tag.toLowerCase().includes(q));
      return okCat && okQuery;
    });
  }, [i18n, category, query]);

  return (
    <div className="flex h-dvh flex-col bg-bg-secondary">
      <AppTopBar title={t('techniciansTitle')} showBack onBack={onBack} />

      <div className="px-4 pb-2.5 pt-1.5">
        <div className="relative">
          <Search
            size={19}
            aria-hidden="true"
            className="pointer-events-none absolute start-3.5 top-1/2 -translate-y-1/2 text-slate-600"
          />
          <input
            type="search"
            value={query}
            onChange={(e) => setQuery(e.target.value)}
            placeholder={t('techSearchHint')}
            aria-label={t('techSearchHint')}
            className="min-h-[44px] w-full rounded-[12px] border border-slate-200 bg-white py-2.5 pe-3 ps-10 text-[14px] text-ink placeholder:text-slate-500 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-primary"
          />
        </div>
      </div>

      <div
        role="tablist"
        aria-label={t('techniciansTitle')}
        className="no-scrollbar flex gap-1.5 overflow-x-auto px-4 pb-2.5"
      >
        {CATEGORIES.map((cat) => {
          const on = cat === category;
          const label = cat === null ? t('categoryAll') : techCategoryLabel(cat, i18n);
          return (
            <button
              key={cat ?? 'all'}
              type="button"
              role="tab"
              aria-selected={on}
              onClick={() => setCategory(cat)}
              className={`press-scale min-h-[38px] shrink-0 rounded-full text-[12.5px] font-bold transition-colors focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-primary ${
                on
                  ? 'bg-primary-deep px-4 text-white'
                  : 'border border-slate-200 bg-white px-3.5 text-ink-soft hover:bg-slate-50'
              }`}
            >
              {label}
            </button>
          );
        })}
      </div>

      <div className="flex-1 overflow-y-auto px-4 pb-4 pt-2">
        {visible.length === 0 ? (
          <div className="flex h-full items-center justify-center text-[15px] text-slate-600">
            {t('noMatchingTechs')}
          </div>
        ) : (
          <div className="space-y-3">
            {visible.map((tech) => {
              const badgeLabel = tech.availableNow
                ? t('availableNow')
                : i18n.etaWithinMinutes(tech.etaMinutes);
              return (
                <article
                  key={tech.id}
                  style={{ boxShadow: AppShadows.card }}
                  className="anim-fade-slide rounded-[16px] border border-line-strong bg-white p-4"
                >
                  <div className="flex items-start gap-3">
                    <TechAvatar size={48} online={tech.availableNow} />
                    <div className="min-w-0 flex-1 text-start">
                      <div className="flex items-center gap-1">
                        <h2 className="truncate text-[16px] font-bold text-ink">
                          {tech.name}
                        </h2>
                        <BadgeCheck size={16} color={AppColors.navy} className="shrink-0" aria-hidden="true" />
                      </div>
                      <p className="text-[12.5px] leading-[18px] text-slate-600">
                        {tech.specialty}
                      </p>
                    </div>
                    <span
                      style={{
                        backgroundColor: tech.availableNow ? AppColors.okPill : AppColors.blue100,
                        color: tech.availableNow ? AppColors.successDeep : AppColors.primary,
                      }}
                      className="inline-flex shrink-0 items-center gap-1 rounded-full px-3 py-1 text-[12px] font-semibold"
                    >
                      <span>{badgeLabel}</span>
                      {tech.availableNow ? (
                        <CheckCircle2 size={14} aria-hidden="true" />
                      ) : (
                        <Clock size={14} aria-hidden="true" />
                      )}
                    </span>
                  </div>

                  <div className="mt-3 flex items-center rounded-[12px] bg-surface-soft px-3 py-2 text-[12.5px]">
                    <Star size={15} fill={AppColors.navy} color={AppColors.navy} aria-hidden="true" />
                    <span className="ms-1 font-medium text-ink">
                      {i18n.ratingWithReviews(tech.rating, tech.reviews)}
                    </span>
                    <div className="flex-1" />
                    <Navigation size={15} color={AppColors.slate600} aria-hidden="true" />
                    <span className="ms-1 font-medium text-slate-600">
                      {t('distanceKm', { km: tech.km })}
                    </span>
                  </div>

                  <button
                    type="button"
                    onClick={() => onSelectTechnician(tech)}
                    className="press-scale mt-3 flex min-h-[46px] w-full items-center justify-center rounded-[12px] bg-primary text-[14.5px] font-bold text-white transition-colors hover:bg-primary-hover focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-primary focus-visible:ring-offset-2"
                  >
                    {t('viewDetails')}
                  </button>
                </article>
              );
            })}
          </div>
        )}
      </div>
    </div>
  );
};
