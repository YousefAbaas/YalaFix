import { describe, expect, it } from 'bun:test';
import ar from '../i18n/ar.json';
import en from '../i18n/en.json';
import { arabicPluralCategory, buildI18nHelpers } from '../i18n/helpers';
import { getSampleData } from '../data/sampleData';

function extractPlaceholders(value: string): string[] {
  return Array.from(
    new Set(Array.from(value.matchAll(/\{([a-zA-Z0-9_]+)\}/g)).map((m) => m[1])),
  ).sort();
}

describe('i18n parity (311 keys)', () => {
  const enKeys = Object.keys(en).sort();
  const arKeys = Object.keys(ar).sort();

  it('preserves all 311 English and Arabic keys with 100% parity', () => {
    expect(enKeys.length).toBe(311);
    expect(arKeys.length).toBe(311);
    expect(arKeys).toEqual(enKeys);
  });

  it('has non-empty strings and matching placeholders for every key', () => {
    const enDict = en as Record<string, string>;
    const arDict = ar as Record<string, string>;
    for (const key of enKeys) {
      expect(enDict[key].trim().length).toBeGreaterThan(0);
      expect(arDict[key].trim().length).toBeGreaterThan(0);
      expect(extractPlaceholders(arDict[key])).toEqual(extractPlaceholders(enDict[key]));
    }
  });
});

describe('CLDR Arabic plural rules & helpers', () => {
  it('classifies all 6 Arabic CLDR categories accurately', () => {
    expect(arabicPluralCategory(0)).toBe('zero');
    expect(arabicPluralCategory(1)).toBe('one');
    expect(arabicPluralCategory(2)).toBe('two');
    expect(arabicPluralCategory(3)).toBe('few');
    expect(arabicPluralCategory(10)).toBe('few');
    expect(arabicPluralCategory(11)).toBe('many');
    expect(arabicPluralCategory(99)).toBe('many');
    expect(arabicPluralCategory(100)).toBe('other');
    expect(arabicPluralCategory(101)).toBe('other');
    expect(arabicPluralCategory(102)).toBe('other');
    expect(arabicPluralCategory(103)).toBe('few');
    expect(arabicPluralCategory(111)).toBe('many');
  });

  it('formats etaWithinMinutes and reviews correctly in AR and EN', () => {
    const arI18n = buildI18nHelpers('ar', 'ar', ar, en, () => {});
    const enI18n = buildI18nHelpers('en', 'en', en, en, () => {});

    expect(arI18n.etaWithinMinutes(0)).toBe('الآن');
    expect(arI18n.etaWithinMinutes(1)).toBe('خلال دقيقة واحدة');
    expect(arI18n.etaWithinMinutes(2)).toBe('خلال دقيقتين');
    expect(arI18n.etaWithinMinutes(5)).toBe('خلال 5 دقائق');
    expect(arI18n.etaWithinMinutes(15)).toBe('خلال 15 دقيقة');

    expect(enI18n.etaWithinMinutes(1)).toBe('Within 1 minute');
    expect(enI18n.etaWithinMinutes(15)).toBe('Within 15 minutes');

    expect(arI18n.reviewsParen(0)).toBe('(لا تقييمات)');
    expect(arI18n.reviewsParen(1)).toBe('(تقييم واحد)');
    expect(arI18n.reviewsParen(2)).toBe('(تقييمان)');
    expect(arI18n.reviewsParen(4)).toBe('(4 تقييمات)');
    expect(arI18n.reviewsParen(12)).toBe('(12 تقييماً)');
    expect(arI18n.ratingWithReviews(4.9, 128)).toBe('4.9 (128 تقييماً)');

    expect(enI18n.reviewsParen(1)).toBe('(1 review)');
    expect(enI18n.reviewsParen(128)).toBe('(128 reviews)');
  });

  it('caches SampleData per locale', () => {
    const arI18n = buildI18nHelpers('ar', 'ar', ar, en, () => {});
    const enI18n = buildI18nHelpers('en', 'en', en, en, () => {});
    expect(getSampleData(arI18n)).toBe(getSampleData(arI18n));
    expect(getSampleData(arI18n)).not.toBe(getSampleData(enI18n));
  });
});
