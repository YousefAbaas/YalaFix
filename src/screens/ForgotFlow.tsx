import React, { useRef, useState } from 'react';
import { ApiException } from '../core/authApi';
import { useAuth } from '../core/AuthContext';
import { authErrorText } from '../core/authErrorText';
import { AttemptLimiter } from '../core/attemptLimiter';
import { isValidEmail, PasswordPolicy } from '../core/validators';
import { useI18n } from '../i18n';
import { useToast } from '../components/Toast';
import { OtpField } from '../components/OtpField';
import { AppField, AuthScaffold, PrimaryButton } from '../components/Widgets';

export const ForgotFlow: React.FC<{ onDone: () => void }> = ({ onDone }) => {
  const i18n = useI18n();
  const { t } = i18n;
  const { showMsg } = useToast();
  const auth = useAuth();

  const [step, setStep] = useState(0);
  const [busy, setBusy] = useState(false);
  const [email, setEmail] = useState('');
  const [code, setCode] = useState('');
  const [pass, setPass] = useState('');
  const [confirm, setConfirm] = useState('');
  const [emailErr, setEmailErr] = useState<string | null>(null);
  const [codeErr, setCodeErr] = useState<string | null>(null);
  const [passErr, setPassErr] = useState<string | null>(null);
  const [confirmErr, setConfirmErr] = useState<string | null>(null);

  const limiterRef = useRef(new AttemptLimiter());

  const run = async (action: () => Promise<void>, onError: (e: ApiException) => void) => {
    setBusy(true);
    try {
      await action();
    } catch (e) {
      if (e instanceof ApiException) onError(e);
      else showMsg(t('errGeneric'));
    } finally {
      setBusy(false);
    }
  };

  const next = async (e?: React.FormEvent) => {
    e?.preventDefault();
    if (busy) return;
    if (step === 0) {
      const err = isValidEmail(email) ? null : t('errEmailCheck');
      setEmailErr(err);
      if (err) return;
      await run(
        async () => {
          await auth.requestPasswordReset(email);
          showMsg(t('resetCodeSent'));
          setStep(1);
        },
        (errVal) => setEmailErr(authErrorText(i18n, errVal)),
      );
      return;
    }

    if (step === 1) {
      if (limiterRef.current.isLocked) {
        setCodeErr(t('errTooManyAttempts', { seconds: limiterRef.current.remainingSeconds }));
        return;
      }
      const err = code.length === 6 ? null : t('errOtpLength');
      setCodeErr(err);
      if (!err) setStep(2);
      return;
    }

    const pErr = PasswordPolicy.isAcceptable(pass, email) ? null : t('errPasswordWeak');
    const cErr = confirm === pass ? null : t('errPasswordMismatch');
    setPassErr(pErr);
    setConfirmErr(cErr);
    if (pErr || cErr) return;

    await run(
      async () => {
        await auth.resetPassword(email, code, pass);
        showMsg(t('passwordChanged'));
        onDone();
      },
      (errVal) => {
        if (errVal.code === 'token_invalid') {
          limiterRef.current.registerFailure();
          setCode('');
          setStep(1);
          setCodeErr(authErrorText(i18n, errVal));
        } else {
          setPassErr(authErrorText(i18n, errVal));
        }
      },
    );
  };

  const titles = [t('forgotTitle'), t('otpTitle'), t('newPasswordTitle')];

  const handleBack = () => {
    if (busy) return;
    if (step > 0) setStep((s) => s - 1);
    else onDone();
  };

  return (
    <AuthScaffold title={titles[step]} onBack={handleBack} bottom={<div />}>
      <form onSubmit={(e) => void next(e)} noValidate className="pt-6">
        <div key={step} className="anim-fade-slide">
          {step === 0 && (
            <AppField
              name="email"
              label={t('enterEmail')}
              hint="me@mail.com"
              type="email"
              autoComplete="email"
              value={email}
              onChange={setEmail}
              error={emailErr}
            />
          )}
          {step === 1 && (
            <OtpField
              value={code}
              error={codeErr}
              onChange={(v) => {
                setCode(v);
                setCodeErr(null);
              }}
            />
          )}
          {step === 2 && (
            <>
              <AppField
                name="new-password"
                label={t('password')}
                hint={t('password')}
                obscure
                autoComplete="new-password"
                value={pass}
                onChange={setPass}
                error={passErr}
              />
              <AppField
                name="confirm-password"
                label={t('confirmPassword')}
                hint={t('confirmPasswordHint')}
                obscure
                autoComplete="new-password"
                value={confirm}
                onChange={setConfirm}
                error={confirmErr}
              />
            </>
          )}
        </div>
        <div className="mt-3">
          <PrimaryButton type="submit" label={t('next')} loading={busy} />
        </div>
      </form>
    </AuthScaffold>
  );
};
