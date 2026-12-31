import React, { useMemo, useState } from 'react';
import {
  AlertCircle,
  AlertTriangle,
  CheckSquare,
  Maximize2,
  MessageSquare,
  Search,
  Wrench,
  XCircle,
} from 'lucide-react';
import { OrderFilter, orderFilterMatches, OrderStatus } from '../data/models';
import { getSampleData, kDemoData } from '../data/sampleData';
import { useI18n } from '../i18n';
import { AppColors, AppShadows } from '../theme';
import { useToast } from '../components/Toast';
import { AppTopBar, EmptyState } from '../components/Widgets';

const FILTERS = [
  OrderFilter.all,
  OrderFilter.inProgress,
  OrderFilter.awaiting,
  OrderFilter.done,
  OrderFilter.cancelled,
];

function getStatusStyle(s: OrderStatus): {
  bg: string;
  fg: string;
  Icon: React.FC<{ size?: number; 'aria-hidden'?: boolean }>;
} {
  switch (s) {
    case OrderStatus.inProgress:
      return { bg: AppColors.slate200, fg: AppColors.navy, Icon: Wrench };
    case OrderStatus.done:
      return { bg: AppColors.okPill, fg: AppColors.successDeep, Icon: CheckSquare };
    case OrderStatus.awaitingApproval:
      return { bg: AppColors.warnSoft, fg: AppColors.warnInk, Icon: AlertCircle };
    case OrderStatus.cancelled:
      return { bg: '#FECACA', fg: '#991B1B', Icon: XCircle };
    case OrderStatus.diagnosing:
      return { bg: AppColors.purpleBg, fg: AppColors.purple, Icon: MessageSquare };
    case OrderStatus.dispute:
      return { bg: '#FECACA', fg: '#991B1B', Icon: AlertTriangle };
  }
}

export const OrdersScreen: React.FC = () => {
  const i18n = useI18n();
  const { t, locale } = i18n;
  const { showMsg } = useToast();
  const [query, setQuery] = useState('');
  const [filter, setFilter] = useState<OrderFilter>(OrderFilter.all);

  const filterLabel = (f: OrderFilter) => {
    switch (f) {
      case OrderFilter.all:
        return t('orderFilterAll');
      case OrderFilter.inProgress:
        return t('orderFilterInProgress');
      case OrderFilter.awaiting:
        return t('orderFilterAwaiting');
      case OrderFilter.done:
        return t('orderFilterDone');
      case OrderFilter.cancelled:
        return t('orderFilterCancelled');
    }
  };

  const statusLabel = (s: OrderStatus) => {
    switch (s) {
      case OrderStatus.inProgress:
        return t('orderStatusInProgress');
      case OrderStatus.done:
        return t('orderStatusDone');
      case OrderStatus.awaitingApproval:
        return t('orderStatusAwaiting');
      case OrderStatus.cancelled:
        return t('orderStatusCancelled');
      case OrderStatus.diagnosing:
        return t('orderStatusDiagnosing');
      case OrderStatus.dispute:
        return t('orderStatusDispute');
    }
  };

  const visible = useMemo(() => {
    if (!kDemoData) return [];
    const q = query.trim().toLowerCase();
    return getSampleData(i18n).orders.filter((o) => {
      if (!orderFilterMatches(filter, o.status)) return false;
      if (!q) return true;
      return o.number.includes(q) || o.device.toLowerCase().includes(q);
    });
  }, [i18n, filter, query]);

  const fmtDate = (d: Date) =>
    d.toLocaleDateString(locale === 'ar' ? 'ar-SA' : 'en-US', {
      year: 'numeric',
      month: 'numeric',
      day: 'numeric',
    });

  return (
    <div className="flex flex-1 flex-col bg-bg-secondary">
      <AppTopBar title={t('ordersTitle')} showBack={false} />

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
            placeholder={t('ordersSearchHint')}
            aria-label={t('ordersSearchHint')}
            className="min-h-[44px] w-full rounded-[12px] border border-slate-200 bg-white py-2.5 pe-3 ps-10 text-[14px] text-ink placeholder:text-slate-500 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-primary"
          />
        </div>
      </div>

      <div
        role="tablist"
        aria-label={t('ordersTitle')}
        className="no-scrollbar flex gap-1.5 overflow-x-auto px-4 pb-2.5"
      >
        {FILTERS.map((f) => {
          const on = f === filter;
          return (
            <button
              key={f}
              type="button"
              role="tab"
              aria-selected={on}
              onClick={() => setFilter(f)}
              className={`press-scale min-h-[38px] shrink-0 rounded-full text-[12.5px] font-bold transition-colors focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-primary ${
                on
                  ? 'bg-primary-deep px-4 text-white'
                  : 'border border-slate-200 bg-white px-3.5 text-ink-soft hover:bg-slate-50'
              }`}
            >
              {filterLabel(f)}
            </button>
          );
        })}
      </div>

      <div className="flex-1 overflow-y-auto px-5 pb-4 pt-2">
        {visible.length === 0 ? (
          <div className="flex h-full items-center justify-center py-12">
            <EmptyState message={t('ordersEmpty')} />
          </div>
        ) : (
          <div className="space-y-3">
            {visible.map((order) => {
              const st = getStatusStyle(order.status);
              const StatusIcon = st.Icon;
              return (
                <article
                  key={order.number}
                  style={{ boxShadow: AppShadows.card }}
                  className="anim-fade-slide overflow-hidden rounded-[16px] border border-line bg-white"
                >
                  <div className="h-1 bg-primary" />
                  <div className="p-4">
                    <div className="flex items-center gap-2">
                      <span className="flex-1 text-start text-[14.5px] font-bold text-navy">
                        {t('orderTitle', { number: order.number, device: order.device })}
                      </span>
                      <span
                        style={{ backgroundColor: st.bg, color: st.fg }}
                        className="inline-flex shrink-0 items-center gap-1 rounded-full px-2.5 py-1 text-[12px] font-semibold"
                      >
                        <StatusIcon size={13} aria-hidden={true} />
                        <span>{statusLabel(order.status)}</span>
                      </span>
                    </div>
                    <div className="mt-3.5 flex items-center justify-between">
                      <span className="text-[13px] font-medium text-slate-600">
                        {fmtDate(order.date)}
                      </span>
                      <button
                        type="button"
                        onClick={() => showMsg(t('orderDetailsSoon'))}
                        className="inline-flex min-h-[44px] items-center gap-1.5 rounded-[12px] px-2.5 text-[12.5px] font-semibold text-primary hover:bg-blue-50 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-primary"
                      >
                        <span>{t('orderViewDetails')}</span>
                        <Maximize2 size={14} aria-hidden="true" />
                      </button>
                    </div>
                  </div>
                </article>
              );
            })}
          </div>
        )}
      </div>
    </div>
  );
};
