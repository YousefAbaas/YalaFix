import React from 'react';
import { useI18n } from '../i18n';
import { AuthScaffold, PrimaryButton } from '../components/Widgets';

export const PermissionsScreen: React.FC<{
  userName: string;
  onFinish: (userName: string) => void;
}> = ({ userName, onFinish }) => {
  const { t } = useI18n();

  const handleFinish = async () => {
    try {
      if (navigator.geolocation) {
        navigator.geolocation.getCurrentPosition(
          () => {},
          () => {},
        );
      }
      if ('Notification' in window && Notification.permission === 'default') {
        await Notification.requestPermission();
      }
    } catch {
      // Non-fatal in browser contexts.
    }
    onFinish(userName);
  };

  return (
    <AuthScaffold
      title={t('createAccount')}
      bottom={<PrimaryButton label={t('createMyAccount')} onClick={() => void handleFinish()} />}
    >
      <p className="text-center text-[14px] leading-[1.6] text-[#0F172A]">
        {t('permissionsIntro')}
      </p>
    </AuthScaffold>
  );
};
