import React, { useState } from 'react';
import { BadgeCheck, CheckCircle2, Star } from 'lucide-react';
import { type Technician } from '../data/models';
import { useI18n } from '../i18n';
import { useToast } from '../components/Toast';
import { AppColors, AppShadows } from '../theme';
import { ResultDialog } from '../components/ResultDialog';
import { AppTopBar, InfoCard, Pill, PrimaryButton, TechAvatar } from '../components/Widgets';

export const TechnicianProfileScreen: React.FC<{
  tech: Technician;
  onBack: () => void;
}> = ({ tech, onBack }) => {
  const i18n = useI18n();
  const { t } = i18n;
  const { showMsg } = useToast();
  const [orderNo, setOrderNo] = useState<string | null>(null);

  const handleOrder = () => {
    // TODO: POST order to backend and use returned order number.
    setOrderNo(`#${1000 + Math.floor(Math.random() * 9000)}`);
  };

  return (
    <div className="flex h-dvh flex-col bg-[#F4F6FB]">
      <AppTopBar title="" showBack onBack={onBack} />

      <div className="flex-1 space-y-4 overflow-y-auto px-4 pb-4">
        <InfoCard className="flex flex-col items-center text-center">
          <TechAvatar size={76} />
          <div className="mt-2 flex items-center gap-1">
            <h1 className="text-[20px] font-bold text-[#0F172A]">{tech.name}</h1>
            <BadgeCheck size={18} color="#254A9B" />
          </div>
          <p className="mt-0.5 text-[14px] text-[#434652]">{tech.specialty}</p>
          {tech.availableNow && (
            <div className="mt-2">
              <Pill
                text={t('availableNow')}
                icon={<CheckCircle2 size={14} />}
                fg={AppColors.success}
                bg={AppColors.okBg}
              />
            </div>
          )}
          <div className="mt-3.5 grid w-full grid-cols-3 items-center divide-x divide-line rtl:divide-x-reverse">
            <div>
              <p className="inline-flex items-center gap-1 text-[15px] font-extrabold text-ink">
                <Star size={14} fill={AppColors.orange} color={AppColors.orange} aria-hidden="true" />
                <span>{tech.rating}</span>
              </p>
              <p className="text-[12px] text-slate-600">{i18n.reviewsParen(tech.reviews)}</p>
            </div>
            <div>
              <p className="text-[15px] font-extrabold text-ink">{tech.years}</p>
              <p className="text-[12px] text-slate-600">{t('yearsOfExperience')}</p>
            </div>
            <div>
              <p className="text-[15px] font-extrabold text-ink">
                {t('distanceKm', { km: tech.km })}
              </p>
              <p className="text-[12px] text-slate-600">{t('awayFromYou')}</p>
            </div>
          </div>
        </InfoCard>

        <section className="text-start">
          <h2 className="mb-2.5 text-[16px] font-bold text-[#0F172A]">
            {t('aboutAndSpecialties')}
          </h2>
          <InfoCard>
            <p className="text-[14px] leading-[1.6] text-[#434652]">{tech.bio}</p>
            <div className="mt-2.5 flex flex-wrap gap-1.5">
              {tech.tags.map((tag) => (
                <Pill
                  key={tag}
                  text={tag}
                  fg={AppColors.navy}
                  bg={AppColors.field}
                  fontSize={12}
                />
              ))}
            </div>
          </InfoCard>
        </section>

        <section className="text-start">
          <h2 className="mb-2.5 text-[16px] font-bold text-[#0F172A]">
            {t('servicesAndPrices')}
          </h2>
          <InfoCard className="px-3.5 py-1">
            {tech.services.map((srv, idx) => (
              <div
                key={idx}
                className={`flex items-center gap-3 py-3 ${
                  idx > 0 ? 'border-t border-[#E5E7EB]' : ''
                }`}
              >
                <div className="min-w-0 flex-1">
                  <p className="text-[14px] font-bold text-[#0F172A]">{srv.title}</p>
                  {srv.note && <p className="mt-0.5 text-[12px] text-[#434652]">{srv.note}</p>}
                </div>
                <span className="shrink-0 text-[14px] font-bold text-[#1E3C7E]">
                  {t('price', { amount: srv.priceSar })}
                </span>
              </div>
            ))}
          </InfoCard>
        </section>

        <section className="text-start">
          <div className="mb-2.5 flex items-center justify-between">
            <h2 className="text-[16px] font-bold text-[#0F172A]">{t('customerReviews')}</h2>
            <button
              type="button"
              onClick={() => showMsg(t('comingSoonAllReviews'))}
              className="min-h-[44px] rounded-[12px] px-2 text-[13px] font-bold text-primary-hover hover:bg-blue-50 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-primary"
            >
              {t('viewAll')}
            </button>
          </div>
          <div className="space-y-2">
            {tech.reviewList.map((rev, idx) => (
              <InfoCard key={idx}>
                <div className="flex items-center justify-between">
                  <span className="text-[14px] font-bold text-[#0F172A]">{rev.author}</span>
                  <span className="inline-flex items-center gap-1 text-[12px] text-[#0F172A]">
                    <Star size={14} fill="#F39C12" color="#F39C12" />
                    <span>{rev.rating}</span>
                  </span>
                </div>
                <p className="mt-1 text-[12px] leading-[1.5] text-[#434652]">{rev.text}</p>
              </InfoCard>
            ))}
          </div>
        </section>
      </div>

      {/* Bottom Sticky Order Bar */}
      <div
        className="flex shrink-0 items-center gap-3 bg-white px-4 py-3"
        style={{ boxShadow: AppShadows.barTop }}
      >
        <div className="flex-[2] text-start">
          <p className="text-[14px] text-[#434652]">{t('inspectionFee')}</p>
          <p className="text-[22px] font-bold leading-tight text-[#0F172A]">
            {t('price', { amount: 75 })}
          </p>
        </div>
        <div className="flex-[3]">
          <PrimaryButton label={t('orderTechNow')} onClick={handleOrder} />
        </div>
      </div>

      {orderNo && (
        <ResultDialog
          title={t('orderConfirmedTitle')}
          subtitle={t('orderConfirmedBody')}
          body={
            <div className="space-y-1.5 rounded-[10px] bg-[#F1F2F8] p-3 text-[12.5px]">
              <div className="flex justify-between">
                <span className="text-[#6B7280]">{t('assignedTechnician')}</span>
                <span className="font-extrabold text-[#0F172A]">{tech.name}</span>
              </div>
              <div className="flex justify-between">
                <span className="text-[#6B7280]">{t('orderNumber')}</span>
                <span className="font-extrabold text-[#0F172A]" dir="ltr">
                  {orderNo}
                </span>
              </div>
              <div className="flex justify-between">
                <span className="text-[#6B7280]">{t('expectedArrival')}</span>
                <span className="font-extrabold text-[#0F172A]">
                  {i18n.etaWithinMinutes(25)}
                </span>
              </div>
            </div>
          }
          primaryLabel={t('ok')}
          onPrimary={() => setOrderNo(null)}
          secondaryLabel={t('trackOrder')}
          onSecondary={() => {
            setOrderNo(null);
            showMsg(t('comingSoonTrackOrder'));
          }}
        />
      )}
    </div>
  );
};
