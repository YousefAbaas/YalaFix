import React, { useState } from 'react';
import { ApiException } from '../core/authApi';
import { useAuth } from '../core/AuthContext';
import { authErrorText } from '../core/authErrorText';
import { isValidEmail } from '../core/validators';
import { useI18n } from '../i18n';
import { useToast } from '../components/Toast';
import { AppColors } from '../theme';
import {
  AppField,
  AuthAlert,
  AuthScaffold,
  GoogleGlyph,
  PrimaryButton,
  SecondaryButton,
} from '../components/Widgets';

export const LoginScreen: React.FC<{
  onAuthenticated: () => void;
  onForgot: () => void;
  onSignup: () => void;
  onVerifyEmail: (email: string, password: string) => void;
  onBack?: () => void;
}> = ({ onAuthenticated, onForgot, onSignup, onVerifyEmail, onBack }) => {
  const i18n = useI18n();
  const { t } = i18n;
  const { showMsg } = useToast();
  const auth = useAuth();

  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [emailErr, setEmailErr] = useState<string | null>(null);
  const [passErr, setPassErr] = useState<string | null>(null);
  const [formErr, setFormErr] = useState<string | null>(null);
  const [loading, setLoading] = useState(false);
  const [needsVerify, setNeedsVerify] = useState(false);

  const submit = async (e?: React.FormEvent) => {
    e?.preventDefault();
    const nextEmailErr = isValidEmail(email) ? null : t('errEmailCheck');
    const nextPassErr = password.length === 0 ? t('errPasswordCheck') : null;
    setEmailErr(nextEmailErr);
    setPassErr(nextPassErr);
    setFormErr(null);
    setNeedsVerify(false);
    if (nextEmailErr || nextPassErr) return;

    setLoading(true);
    try {
      await auth.login(email, password);
      onAuthenticated();
    } catch (err) {
      if (err instanceof ApiException) {
        setFormErr(authErrorText(i18n, err));
        setNeedsVerify(err.code === 'email_not_verified');
      } else {
        setFormErr(t('errGeneric'));
      }
    } finally {
      setLoading(false);
    }
  };

  return (
    <AuthScaffold
      title={t('login')}
      compact
      showWatermark={false}
      onBack={onBack}
      bottom={
        <div className="space-y-2">
          <div className="py-1">
            <div className="h-px w-full bg-[#E2E8F0]" />
          </div>
          <SecondaryButton
            label={t('continueWithGoogle')}
            icon={<GoogleGlyph />}
            onClick={() =>
              // TODO: Google Sign-In OAuth integration
              showMsg(t('comingSoonTab', { title: t('continueWithGoogle') }))
            }
          />
          <SecondaryButton label={t('createAccount')} onClick={onSignup} />
        </div>
      }
    >
      <form onSubmit={submit} noValidate>
        <div className="px-3">
          <AppField
            name="email"
            label={t('email')}
            hint="me@mail.com"
            type="email"
            autoComplete="email"
            value={email}
            onChange={setEmail}
            fillColor={AppColors.blue100}
            error={emailErr}
          />
          <AppField
            name="password"
            label={t('password')}
            hint={t('password')}
            obscure
            autoComplete="current-password"
            value={password}
            onChange={setPassword}
            fillColor={AppColors.blue100}
            error={passErr}
          />
        </div>

        {formErr && (
          <>
            <AuthAlert message={formErr} />
            {needsVerify && (
              <div className="mt-1 text-center">
                <button
                  type="button"
                  onClick={() => onVerifyEmail(email.trim(), password)}
                  className="inline-flex min-h-[44px] items-center justify-center rounded-[10px] px-4 text-[14px] font-bold text-[#254A9B] hover:bg-[#F1F3F8] focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-primary"
                >
                  {t('verifyNow')}
                </button>
              </div>
            )}
          </>
        )}

        <div className="mt-4 text-center">
          <button
            type="button"
            onClick={onForgot}
            className="px-2 py-1 text-[16px] font-bold leading-[26px] text-[#1E3C7E]/77 underline decoration-[#1E3C7E]/77"
          >
            {t('forgotPassword')}
          </button>
        </div>

        <div className="mt-2">
          <PrimaryButton type="submit" label={t('login')} loading={loading} />
        </div>
      </form>
    </AuthScaffold>
  );
};
