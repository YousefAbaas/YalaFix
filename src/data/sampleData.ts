import type { I18nHelpers } from '../i18n';
import {
  Conversation,
  Diagnosis,
  HistoryGroup,
  OrderStatus,
  OrderSummary,
  ReviewItem,
  Severity,
  TechCategory,
  Technician,
} from './models';

export const kDemoData: boolean = import.meta.env.VITE_DEMO_DATA === 'true';

const sampleDataCache = new Map<string, SampleData>();

export function getSampleData(i18n: I18nHelpers): SampleData {
  const key = i18n.locale;
  const cached = sampleDataCache.get(key);
  if (cached) return cached;
  const created = new SampleData(i18n);
  sampleDataCache.set(key, created);
  return created;
}

export function techCategoryLabel(category: TechCategory, i18n: I18nHelpers): string {
  switch (category) {
    case TechCategory.ac:
      return i18n.t('categoryAc');
    case TechCategory.plumbing:
      return i18n.t('categoryPlumbing');
    case TechCategory.electrical:
      return i18n.t('categoryElectrical');
    case TechCategory.electronics:
      return i18n.t('categoryElectronics');
  }
}

export class SampleData {
  constructor(private readonly i18n: I18nHelpers) {}

  private get reviews(): ReviewItem[] {
    const { t } = this.i18n;
    return [
      { author: t('sampleReviewerName'), rating: 5.0, text: t('sampleReviewText') },
      { author: t('sampleReviewerName'), rating: 5.0, text: t('sampleReviewText') },
    ];
  }

  get orders(): OrderSummary[] {
    const { t } = this.i18n;
    const d = new Date(2026, 4, 30);
    return [
      { number: '1239', device: t('sampleOrderMicrowave'), date: d, status: OrderStatus.done },
      {
        number: '4567',
        device: t('sampleOrderWaterHeater'),
        date: d,
        status: OrderStatus.inProgress,
      },
      {
        number: '4578',
        device: t('sampleOrderPhone'),
        date: d,
        status: OrderStatus.awaitingApproval,
      },
      { number: '5678', device: t('sampleOrderTv'), date: d, status: OrderStatus.cancelled },
      {
        number: '0987',
        device: t('sampleOrderHairDryer'),
        date: d,
        status: OrderStatus.diagnosing,
      },
      { number: '1240', device: t('sampleOrderGasLeak'), date: d, status: OrderStatus.dispute },
    ];
  }

  get technicians(): Technician[] {
    const { t } = this.i18n;
    return [
      {
        id: 'khaled',
        name: t('sampleTechKhaledName'),
        specialty: t('sampleTechKhaledSpecialty'),
        bio: t('sampleTechKhaledBio'),
        category: TechCategory.ac,
        rating: 4.9,
        km: 1.4,
        reviews: 128,
        years: 7,
        etaMinutes: 0,
        availableNow: true,
        tags: [t('tagSplit'), t('tagCentral'), t('tagLeakDetection')],
        services: [
          {
            title: t('serviceInspectDiagnose'),
            priceSar: 75,
            note: t('serviceInspectDiagnoseNote'),
          },
          {
            title: t('serviceCleaningMaintenance'),
            priceSar: 150,
            note: t('serviceCleaningMaintenanceNote'),
          },
          {
            title: t('serviceRefrigerantRefill'),
            priceSar: 220,
            note: t('serviceRefrigerantRefillNote'),
          },
        ],
        reviewList: this.reviews,
      },
      {
        id: 'ahmed',
        name: t('sampleTechAhmedName'),
        specialty: t('sampleTechAhmedSpecialty'),
        bio: t('sampleTechAhmedBio'),
        category: TechCategory.plumbing,
        rating: 4.9,
        km: 1.2,
        reviews: 128,
        years: 9,
        etaMinutes: 0,
        availableNow: true,
        tags: [t('tagLeakDetection'), t('tagPipework'), t('tagHeaters')],
        services: [
          { title: t('serviceLeakInspect'), priceSar: 75 },
          { title: t('servicePipeRepair'), priceSar: 180 },
          { title: t('serviceHeaterInstall'), priceSar: 200 },
        ],
        reviewList: this.reviews,
      },
      {
        id: 'saeed',
        name: t('sampleTechSaeedName'),
        specialty: t('sampleTechSaeedSpecialty'),
        bio: t('sampleTechSaeedBio'),
        category: TechCategory.electrical,
        rating: 4.9,
        km: 1.4,
        reviews: 128,
        years: 6,
        etaMinutes: 20,
        availableNow: false,
        tags: [t('tagPanels'), t('tagLighting'), t('tagBreakers')],
        services: [
          { title: t('serviceElectricalInspect'), priceSar: 75 },
          { title: t('serviceBreakerReplace'), priceSar: 160 },
          { title: t('serviceWiringPoint'), priceSar: 120 },
        ],
        reviewList: this.reviews,
      },
    ];
  }

  get bestLeakPlumber(): Technician {
    return this.technicians[1];
  }

  get conversations(): Conversation[] {
    const { t } = this.i18n;
    const plumber = this.bestLeakPlumber;
    return [
      { tech: plumber, last: t('sampleChatMsg3'), time: t('sampleTime1146'), unread: true },
      { tech: plumber, last: t('sampleChatMsg3'), time: t('sampleTime1146'), unread: false },
      { tech: plumber, last: t('sampleChatMsg3'), time: t('sampleTime1146'), unread: false },
      { tech: plumber, last: t('sampleChatMsg3'), time: t('sampleYesterday'), unread: false },
      { tech: plumber, last: t('sampleChatMsg3'), time: t('sampleDateNov14'), unread: false },
    ];
  }

  get history(): HistoryGroup[] {
    const { t } = this.i18n;
    return [
      {
        title: t('historyToday'),
        items: [
          { title: t('historyFaucetRepair'), time: '12:40' },
          { title: t('historyFaucetRepair'), time: '09:15' },
        ],
      },
      {
        title: t('historyYesterday'),
        items: [
          { title: t('historyFaucetRepair'), time: t('sampleYesterday') },
          { title: t('historyFaucetRepair'), time: t('sampleYesterday') },
        ],
      },
      {
        title: t('historyLastWeek'),
        items: [
          { title: t('historyFaucetRepair'), time: '22/11' },
          { title: t('historyFaucetRepair'), time: '22/11' },
        ],
      },
    ];
  }

  private matches(keywords: string, text: string): boolean {
    const lower = text.toLowerCase();
    return keywords.split('|').some((k) => k.length > 0 && lower.includes(k));
  }

  /// Keyword-based stand-in for the real diagnosis endpoint.
  diagnose(text: string): Diagnosis {
    const { t } = this.i18n;
    if (this.matches(t('dangerKeywords'), text)) {
      return {
        severity: Severity.danger,
        heading: t('dangerHeading'),
        steps: [t('dangerStep1'), t('dangerStep2'), t('dangerStep3')],
        note: t('dangerNote'),
      };
    }
    if (this.matches(t('complexKeywords'), text)) {
      return {
        severity: Severity.complex,
        heading: t('safetyHeadingColon'),
        steps: [t('safetyStep1'), t('safetyStep2'), t('safetyStep3')],
        note: t('safetyNoteFull'),
      };
    }
    return {
      severity: Severity.simple,
      heading: t('simpleHeading'),
      steps: [t('simpleStep1'), t('simpleStep2'), t('simpleStep3')],
      note: t('simpleNote'),
    };
  }
}
