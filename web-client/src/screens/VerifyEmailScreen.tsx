import React, { useCallback, useEffect, useRef, useState } from 'react';
import { ApiException } from '../core/authApi';
import { useAuth } from '../core/AuthContext';
import { authErrorText } from '../core/authErrorText';
import { useI18n } from '../i18n';
import { useToast } from '../components/Toast';
import { OtpField } from '../components/OtpField';
import { AuthScaffold, PrimaryButton, SecondaryButton } from '../components/Widgets';

const COOLDOWN_SECONDS = 30;

export const VerifyEmailScreen: React.FC<{
  email: string;
  password: string;
  sendCodeOnOpen?: boolean;
  onVerified: () => void;
  onBack?: () => void;
}> = ({ email, password, sendCodeOnOpen = false, onVerified, onBack }) => {
  const i18n = useI18n();
  const { t } = i18n;
  const { showMsg } = useToast();
  const auth = useAuth();

  const [code, setCode] = useState('');
  const [busy, setBusy] = useState(false);
  const [verified, setVerified] = useState(false);
  const [err, setErr] = useState<string | null>(null);
  const [cooldown, setCooldown] = useState(sendCodeOnOpen ? 0 : COOLDOWN_SECONDS);
  const mountedRef = useRef(true);
  const sentOnOpenRef = useRef(false);

  useEffect(() => {
    mountedRef.current = true;
    return () => {
      mountedRef.current = false;
    };
  }, []);

  const resend = useCallback(
    async (announce = true) => {
      if (busy) return;
      setBusy(true);
      setErr(null);
      try {
        await auth.requestEmailVerification(email);
        if (!mountedRef.current) return;
        setCooldown(COOLDOWN_SECONDS);
        if (announce) showMsg(t('codeResent'));
      } catch (e) {
        if (!mountedRef.current) return;
        if (e instanceof ApiException) setErr(authErrorText(i18n, e));
        else setErr(t('errGeneric'));
      } finally {
        if (mountedRef.current) setBusy(false);
      }
    },
    [auth, busy, email, i18n, showMsg, t],
  );

  useEffect(() => {
    if (sendCodeOnOpen && !sentOnOpenRef.current) {
      sentOnOpenRef.current = true;
      void resend(false);
    }
  }, [sendCodeOnOpen, resend]);

  // Run exactly one interval while cooldown is active (never recreate every tick).
  const isCoolingDown = cooldown > 0;
  useEffect(() => {
    if (!isCoolingDown) return;
    const id = window.setInterval(() => {
      setCooldown((c) => (c <= 1 ? 0 : c - 1));
    }, 1000);
    return () => window.clearInterval(id);
  }, [isCoolingDown]);

  const verify = async (e?: React.FormEvent) => {
    e?.preventDefault();
    if (busy) return;
    if (code.length !== 6) {
      setErr(t('errOtpLength'));
      return;
    }
    setBusy(true);
    setErr(null);
    try {
      if (!verified) {
        await auth.confirmEmailVerification(email, code);
        if (!mountedRef.current) return;
        setVerified(true);
      }
      await auth.login(email, password);
      if (!mountedRef.current) return;
      onVerified();
    } catch (errVal) {
      if (!mountedRef.current) return;
      if (errVal instanceof ApiException) setErr(authErrorText(i18n, errVal));
      else setErr(t('errGeneric'));
    } finally {
      if (mountedRef.current) setBusy(false);
    }
  };

  return (
    <AuthScaffold
      title={t('verifyEmailTitle')}
      onBack={onBack}
      bottom={
        <SecondaryButton
          label={cooldown > 0 ? `${t('resendCode')} (${cooldown})` : t('resendCode')}
          disabled={cooldown > 0 || busy}
          onClick={() => void resend(true)}
        />
      }
    >
      <form onSubmit={(e) => void verify(e)} noValidate className="pt-6 text-start">
        <p className="text-[14px] leading-[1.6] text-slate-600">{t('verifyEmailBody')}</p>
        <p dir="ltr" className="mt-1 text-start text-[15px] font-bold text-ink">
          {email}
        </p>
        <div className="mt-6">
          <OtpField
            value={code}
            error={err}
            onChange={(val) => {
              setCode(val);
              setErr(null);
            }}
          />
        </div>
        <div className="mt-5">
          <PrimaryButton type="submit" label={t('verifyAction')} loading={busy} />
        </div>
      </form>
    </AuthScaffold>
  );
};
