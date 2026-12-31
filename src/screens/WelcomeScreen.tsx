import React, { useState } from 'react';
import { Globe } from 'lucide-react';
import { useI18n } from '../i18n';
import { useToast } from '../components/Toast';
import { LanguageSheet } from '../components/LanguageSheet';
import {
  AppLogo,
  BlueprintBackground,
  GoogleGlyph,
  PrimaryButton,
  SecondaryButton,
} from '../components/Widgets';

export const WelcomeScreen: React.FC<{
  onLogin: () => void;
  onSignup: () => void;
}> = ({ onLogin, onSignup }) => {
  const { t } = useI18n();
  const { showMsg } = useToast();
  const [langOpen, setLangOpen] = useState(false);

  return (
    <div className="relative flex min-h-dvh flex-1 flex-col bg-white">
      <BlueprintBackground />

      <div className="relative z-10 flex justify-end px-2 pt-2">
        <button
          type="button"
          onClick={() => setLangOpen(true)}
          aria-label={t('languageTitle')}
          title={t('languageTitle')}
          className="flex h-10 w-10 items-center justify-center rounded-full text-[#183065] hover:bg-black/5"
        >
          <Globe size={22} />
        </button>
      </div>

      <div className="relative z-10 flex flex-1 flex-col items-center px-6">
        <div className="mt-[48px] anim-pop-in">
          <AppLogo height={150} />
        </div>

        <div className="mt-[86px] w-full space-y-3.5 anim-fade-slide">
          <PrimaryButton label={t('loginWithEmail')} onClick={onLogin} />
          <SecondaryButton
            label={t('continueWithGoogle')}
            icon={<GoogleGlyph />}
            onClick={() =>
              // TODO: Google Sign-In OAuth integration
              showMsg(t('comingSoonTab', { title: t('continueWithGoogle') }))
            }
          />
        </div>

        <button
          type="button"
          onClick={onSignup}
          className="mt-[18px] rounded-lg px-4 py-2 text-[15px] font-bold text-[#183065] hover:bg-black/5"
        >
          {t('createNewAccount')}
        </button>

        <div className="flex-1" />
        <p className="pb-6 text-center text-[13px] text-[#0F172A]">{t('termsNotice')}</p>
      </div>

      <LanguageSheet open={langOpen} onClose={() => setLangOpen(false)} />
    </div>
  );
};
