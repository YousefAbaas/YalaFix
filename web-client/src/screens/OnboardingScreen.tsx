import React, { useState } from 'react';
import { useI18n } from '../i18n';
import { PrimaryButton, StepDots } from '../components/Widgets';

const IMAGES = [
  { webp: '/assets/images/onboarding1.webp', png: '/assets/images/onboarding1.png' },
  { webp: '/assets/images/onboarding2.webp', png: '/assets/images/onboarding2.png' },
  { webp: '/assets/images/onboarding3.webp', png: '/assets/images/onboarding3.png' },
];

export const OnboardingScreen: React.FC<{ onFinish: () => void }> = ({ onFinish }) => {
  const { t } = useI18n();
  const [index, setIndex] = useState(0);

  const pages = [
    { image: IMAGES[0], title: t('onb1Title'), body: t('onb1Body') },
    { image: IMAGES[1], title: t('onb2Title'), body: t('onb2Body') },
    { image: IMAGES[2], title: t('onb3Title'), body: t('onb3Body') },
  ];
  const last = index === pages.length - 1;
  const page = pages[index];

  const handleNext = () => {
    if (last) onFinish();
    else setIndex((i) => i + 1);
  };

  return (
    <div className="flex min-h-dvh flex-1 flex-col bg-white">
      <div className="flex justify-start px-3 pt-3">
        <button
          type="button"
          onClick={onFinish}
          className="min-h-[44px] rounded-[12px] px-4 py-2 text-[14px] font-bold text-navy transition-colors hover:bg-black/5 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-primary"
        >
          {t('skip')}
        </button>
      </div>

      <div
        key={index}
        className="anim-fade-slide flex flex-1 flex-col items-center justify-center px-6 text-center"
      >
        <div className="flex w-full flex-1 items-center justify-center py-4">
          <picture>
            <source srcSet={page.image.webp} type="image/webp" />
            <img
              src={page.image.png}
              alt={page.title}
              width={340}
              height={336}
              decoding="async"
              fetchPriority={index === 0 ? 'high' : 'auto'}
              className="max-h-[340px] w-auto object-contain"
            />
          </picture>
        </div>
        <h1 className="mt-4 text-[22px] font-extrabold text-ink">{page.title}</h1>
        <p className="mt-2 max-w-[340px] text-[15px] leading-[1.6] text-slate-600">
          {page.body}
        </p>
      </div>

      <div className="mt-6 flex justify-center">
        <StepDots current={index} total={pages.length} />
      </div>

      <div className="mt-8 px-6 pb-12">
        <PrimaryButton label={last ? t('startNow') : t('next')} onClick={handleNext} />
      </div>
    </div>
  );
};
