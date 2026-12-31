export type LocaleCode = 'en' | 'ar';
export type LocalePreference = LocaleCode | null; // null = follow system language
export type TranslationKey = keyof typeof import('./en.json');

export interface I18nHelpers {
  locale: LocaleCode;
  preference: LocalePreference;
  isRtl: boolean;
  setPreference: (pref: LocalePreference) => void;
  t: (key: TranslationKey, vars?: Record<string, string | number>) => string;
  etaWithinMinutes: (count: number) => string;
  reviewsParen: (count: number) => string;
  ratingWithReviews: (rating: number, count: number) => string;
}

export function arabicPluralCategory(
  n: number,
): 'zero' | 'one' | 'two' | 'few' | 'many' | 'other' {
  if (n === 0) return 'zero';
  if (n === 1) return 'one';
  if (n === 2) return 'two';
  const mod100 = n % 100;
  if (mod100 >= 3 && mod100 <= 10) return 'few';
  if (mod100 >= 11 && mod100 <= 99) return 'many';
  return 'other';
}

export function buildI18nHelpers(
  locale: LocaleCode,
  preference: LocalePreference,
  dict: Record<string, string>,
  fallbackDict: Record<string, string> | undefined,
  setPreference: (pref: LocalePreference) => void,
): I18nHelpers {
  const t = (key: TranslationKey, vars?: Record<string, string | number>): string => {
    let text = dict[key] ?? fallbackDict?.[key] ?? key;
    if (vars) {
      for (const [k, v] of Object.entries(vars)) {
        text = text.replaceAll(`{${k}}`, String(v));
      }
    }
    return text;
  };

  const etaWithinMinutes = (count: number): string => {
    if (locale === 'ar') {
      const cat = arabicPluralCategory(count);
      switch (cat) {
        case 'zero':
          return 'الآن';
        case 'one':
          return 'خلال دقيقة واحدة';
        case 'two':
          return 'خلال دقيقتين';
        case 'few':
          return `خلال ${count} دقائق`;
        default:
          return `خلال ${count} دقيقة`;
      }
    }
    return count === 1 ? 'Within 1 minute' : `Within ${count} minutes`;
  };

  const formatReviewsWord = (count: number): string => {
    if (locale === 'ar') {
      const cat = arabicPluralCategory(count);
      switch (cat) {
        case 'zero':
          return 'لا تقييمات';
        case 'one':
          return 'تقييم واحد';
        case 'two':
          return 'تقييمان';
        case 'few':
          return `${count} تقييمات`;
        case 'many':
          return `${count} تقييماً`;
        default:
          return `${count} تقييم`;
      }
    }
    return count === 1 ? '1 review' : `${count} reviews`;
  };

  const reviewsParen = (count: number): string => `(${formatReviewsWord(count)})`;

  const ratingWithReviews = (rating: number, count: number): string =>
    `${rating} (${formatReviewsWord(count)})`;

  return {
    locale,
    preference,
    isRtl: locale === 'ar',
    setPreference,
    t,
    etaWithinMinutes,
    reviewsParen,
    ratingWithReviews,
  };
}
