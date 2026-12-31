import React, { useMemo, useState } from 'react';
import { Bell, Check, Search } from 'lucide-react';
import { type Technician } from '../data/models';
import { getSampleData } from '../data/sampleData';
import { useI18n } from '../i18n';
import { AppShadows } from '../theme';
import { AppTopBar, TechAvatar } from '../components/Widgets';

export const MessagesScreen: React.FC<{
  showBack?: boolean;
  onBack?: () => void;
  onOpenChat: (tech: Technician) => void;
}> = ({ showBack = false, onBack, onOpenChat }) => {
  const i18n = useI18n();
  const { t } = i18n;
  const [query, setQuery] = useState('');

  const allConversations = useMemo(() => getSampleData(i18n).conversations, [i18n]);
  const conversations = useMemo(() => {
    const q = query.trim().toLowerCase();
    if (!q) return allConversations;
    return allConversations.filter(
      (c) =>
        c.tech.name.toLowerCase().includes(q) ||
        c.last.toLowerCase().includes(q),
    );
  }, [allConversations, query]);
  const unreadCount = useMemo(
    () => allConversations.filter((c) => c.unread).length,
    [allConversations],
  );

  return (
    <div className="flex flex-1 flex-col bg-bg-secondary">
      <AppTopBar
        title={t('conversationsTitle')}
        badge={unreadCount}
        showBack={showBack}
        onBack={onBack}
      />

      <div className="px-4 pb-2.5 pt-1">
        <div className="relative">
          <input
            type="search"
            value={query}
            onChange={(e) => setQuery(e.target.value)}
            placeholder={t('searchHint')}
            aria-label={t('searchHint')}
            className="min-h-[46px] w-full rounded-[24px] border border-slate-200 bg-white py-2.5 pe-10 ps-4 text-[14px] text-ink placeholder:text-slate-500 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-primary"
          />
          <Search
            size={18}
            aria-hidden="true"
            className="pointer-events-none absolute end-4 top-1/2 -translate-y-1/2 text-slate-600"
          />
        </div>
      </div>

      <div className="flex-1 overflow-y-auto px-3 pb-3">
        {conversations.map((c, i) => (
          <button
            key={i}
            type="button"
            onClick={() => onOpenChat(c.tech)}
            className="press-scale anim-fade-slide flex min-h-[68px] w-full items-center gap-3 rounded-[16px] px-2.5 py-2 text-start transition-colors hover:bg-white focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-primary"
          >
            <TechAvatar size={52} online={c.tech.availableNow} />
            <div className="min-w-0 flex-1">
              <p className="text-[15px] font-extrabold text-ink">{c.tech.name}</p>
              <div className="mt-0.5 flex items-center gap-1.5">
                {c.unread && (
                  <span aria-hidden="true" className="h-2 w-2 shrink-0 rounded-full bg-primary" />
                )}
                <p
                  className={`truncate text-[13px] ${
                    c.unread ? 'font-bold text-ink' : 'font-normal text-slate-600'
                  }`}
                >
                  {c.last}
                </p>
              </div>
            </div>
            <span className="shrink-0 text-[12px] text-slate-600">{c.time}</span>
          </button>
        ))}
      </div>
    </div>
  );
};

export const NotificationsScreen: React.FC<{ onBack: () => void }> = ({ onBack }) => {
  const { t } = useI18n();
  const [items, setItems] = useState<{ text: string; read: boolean }[]>([
    { text: t('sampleNotification'), read: false },
  ]);

  const unread = items.filter((e) => !e.read).length;

  return (
    <div className="flex min-h-dvh flex-1 flex-col bg-bg-secondary">
      <AppTopBar title={t('notificationsTitle')} badge={unread} showBack onBack={onBack} />

      <div className="px-4 pb-2.5 pt-1 text-start">
        <button
          type="button"
          disabled={unread === 0}
          onClick={() => setItems((prev) => prev.map((it) => ({ ...it, read: true })))}
          className="press-scale inline-flex min-h-[44px] items-center gap-1.5 rounded-[12px] bg-primary px-4 py-2 text-[13px] font-bold text-white transition-colors hover:bg-primary-hover focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-primary disabled:opacity-45"
        >
          <Check size={16} aria-hidden="true" />
          <span>{t('markAllRead')}</span>
        </button>
      </div>

      <div className="flex-1 overflow-y-auto px-4 pb-4">
        {items.length === 0 ? (
          <div className="flex h-full items-center justify-center text-[15px] text-slate-600">
            {t('noNotifications')}
          </div>
        ) : (
          <div className="space-y-2.5">
            {items.map((item, i) => (
              <div
                key={i}
                style={!item.read ? { boxShadow: AppShadows.card } : undefined}
                className={`anim-fade-slide flex items-center gap-3 rounded-[16px] border border-line p-4 transition-colors ${
                  item.read ? 'bg-transparent' : 'bg-white'
                }`}
              >
                <Bell
                  size={20}
                  aria-hidden="true"
                  className={item.read ? 'text-slate-500' : 'text-primary'}
                />
                <span
                  className={`text-start text-[14px] ${
                    item.read ? 'font-normal text-ink-soft' : 'font-bold text-ink'
                  }`}
                >
                  {item.text}
                </span>
              </div>
            ))}
          </div>
        )}
      </div>
    </div>
  );
};
