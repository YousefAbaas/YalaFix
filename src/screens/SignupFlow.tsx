import React, { lazy, Suspense, useEffect, useRef, useState } from 'react';
import { ApiException } from '../core/authApi';
import { useAuth } from '../core/AuthContext';
import { authErrorText } from '../core/authErrorText';
import { sanitizeChatText } from '../core/textSanitizer';
import { isValidEmail, PasswordPolicy } from '../core/validators';
import { useI18n } from '../i18n';
import { useToast } from '../components/Toast';
import { ErrorBoundary } from '../components/ErrorBoundary';
import { AppLoadingView } from '../components/GearMark';
import { type LatLngPoint } from '../components/LocationPicker';
import {
  AppField,
  AuthAlert,
  AuthScaffold,
  PrimaryButton,
  SecondaryButton,
  StepDots,
} from '../components/Widgets';
import { VerifyEmailScreen } from './VerifyEmailScreen';

const LazyLocationPicker = lazy(() =>
  import('../components/LocationPicker').then((m) => ({ default: m.LocationPicker })),
);

export const SignupFlow: React.FC<{
  onLogin: () => void;
  onComplete: (userName: string) => void;
  onBack?: () => void;
}> = ({ onLogin, onComplete, onBack }) => {
  const i18n = useI18n();
  const { t } = i18n;
  const { showMsg } = useToast();
  const auth = useAuth();

  const [step, setStep] = useState(0);
  const [verifying, setVerifying] = useState(false);

  const [name, setName] = useState('');
  const [email, setEmail] = useState('');
  const [pass, setPass] = useState('');
  const [confirm, setConfirm] = useState('');
  const [agreed, setAgreed] = useState(false);
  const [termsErr, setTermsErr] = useState(false);

  const [gov, setGov] = useState('');
  const [city, setCity] = useState('');
  const [area, setArea] = useState('');
  const [extra, setExtra] = useState('');

  const [nameErr, setNameErr] = useState<string | null>(null);
  const [emailErr, setEmailErr] = useState<string | null>(null);
  const [passErr, setPassErr] = useState<string | null>(null);
  const [confirmErr, setConfirmErr] = useState<string | null>(null);
  const [govErr, setGovErr] = useState<string | null>(null);
  const [cityErr, setCityErr] = useState<string | null>(null);
  const [areaErr, setAreaErr] = useState<string | null>(null);
  const [formErr, setFormErr] = useState<string | null>(null);

  const [coords, setCoords] = useState<LatLngPoint | null>(null);
  const [locating, setLocating] = useState(false);
  const [busy, setBusy] = useState(false);
  const [registeredEmail, setRegisteredEmail] = useState<string | null>(null);
  const [registeredPassword, setRegisteredPassword] = useState<string | null>(null);
  const mountedRef = useRef(true);

  useEffect(() => {
    mountedRef.current = true;
    return () => {
      mountedRef.current = false;
    };
  }, []);

  const validateAccount = (): boolean => {
    const nE = name.trim().length < 2 ? t('errNameRequired') : null;
    const eE = isValidEmail(email) ? null : t('errEmailCheck');
    const pE = PasswordPolicy.isAcceptable(pass, email) ? null : t('errPasswordWeak');
    const cE = confirm === pass ? null : t('errPasswordMismatch');
    setNameErr(nE);
    setEmailErr(eE);
    setPassErr(pE);
    setConfirmErr(cE);
    setTermsErr(!agreed);
    return !nE && !eE && !pE && !cE && agreed;
  };

  const validateAddress = (): boolean => {
    const gE = gov.trim().length === 0 ? t('errGovernorateRequired') : null;
    const cE = city.trim().length === 0 ? t('errCityRequired') : null;
    const aE = area.trim().length === 0 ? t('errDistrictRequired') : null;
    setGovErr(gE);
    setCityErr(cE);
    setAreaErr(aE);
    return !gE && !cE && !aE;
  };

  const registerAndVerify = async () => {
    const cleanEmail = email.trim();
    if (registeredEmail === cleanEmail && registeredPassword !== pass) {
      setPassErr(t('errPasswordChangedAfterSignup'));
      return;
    }
    setBusy(true);
    setFormErr(null);
    try {
      if (registeredEmail !== cleanEmail) {
        await auth.registerCustomer(
          sanitizeChatText(name, 150),
          cleanEmail,
          pass,
        );
        setRegisteredEmail(cleanEmail);
        setRegisteredPassword(pass);
      }
      setVerifying(true);
    } catch (err) {
      if (err instanceof ApiException) {
        const msg = authErrorText(i18n, err);
        if (err.code === 'email_already_registered') setEmailErr(msg);
        else setFormErr(msg);
      } else {
        setFormErr(t('errGeneric'));
      }
    } finally {
      setBusy(false);
    }
  };

  const useCurrentLocation = () => {
    if (locating) return;
    if (!navigator.geolocation) {
      showMsg(t('errLocationFailed'));
      return;
    }
    setLocating(true);
    navigator.geolocation.getCurrentPosition(
      (pos) => {
        if (!mountedRef.current) return;
        setCoords({ lat: pos.coords.latitude, lng: pos.coords.longitude });
        setLocating(false);
      },
      (err) => {
        if (!mountedRef.current) return;
        setLocating(false);
        if (err.code === err.PERMISSION_DENIED) showMsg(t('errLocationPermission'));
        else showMsg(t('errLocationFailed'));
      },
      { enableHighAccuracy: true, timeout: 10_000, maximumAge: 60_000 },
    );
  };

  const next = async () => {
    if (busy) return;
    if (step === 0) {
      if (!validateAccount()) return;
      await registerAndVerify();
      return;
    }
    if (step === 1 && !coords) {
      showMsg(t('errUseLocationFirst'));
      return;
    }
    if (step === 2) {
      if (!validateAddress()) return;
      onComplete(sanitizeChatText(name, 60));
      return;
    }
    setStep((s) => s + 1);
  };

  if (verifying) {
    return (
      <VerifyEmailScreen
        email={email.trim()}
        password={pass}
        onBack={() => setVerifying(false)}
        onVerified={() => {
          setVerifying(false);
          setStep(1);
        }}
      />
    );
  }

  const handleBack = () => {
    if (busy) return;
    if (step === 2) {
      setStep(1);
      return;
    }
    onBack?.();
  };

  return (
    <AuthScaffold
      title={t('createAccount')}
      onBack={step === 2 || onBack ? handleBack : undefined}
      bottom={
        <div>
          <div className="mb-5 flex justify-center">
            <StepDots current={step} total={3} />
          </div>
          <PrimaryButton
            label={step === 1 ? t('confirmLocation') : t('next')}
            loading={busy}
            onClick={() => void next()}
          />
          {step === 0 && (
            <div className="mt-2">
              <SecondaryButton label={t('haveAccount')} onClick={onLogin} />
            </div>
          )}
        </div>
      }
    >
      <div key={step} className="anim-fade-slide">
        {step === 0 && (
          <div>
            <AppField
              label={t('fullName')}
              hint={t('fullNameHint')}
              value={name}
              onChange={setName}
              error={nameErr}
            />
            <AppField
              label={t('email')}
              hint="me@mail.com"
              type="email"
              value={email}
              onChange={setEmail}
              error={emailErr}
            />
            <AppField
              label={t('password')}
              hint={t('password')}
              obscure
              value={pass}
              onChange={setPass}
              error={passErr}
            />
            <AppField
              label={t('confirmPassword')}
              hint={t('confirmPasswordHint')}
              obscure
              value={confirm}
              onChange={setConfirm}
              error={confirmErr}
            />
            <label className="mt-1 flex cursor-pointer items-center gap-2.5 text-start">
              <input
                type="checkbox"
                checked={agreed}
                onChange={(e) => {
                  setAgreed(e.target.checked);
                  setTermsErr(false);
                }}
                className={`h-4 w-4 accent-[#254A9B] ${termsErr ? 'outline outline-2 outline-[#D32F2F]' : ''}`}
              />
              <span className="text-[13px] text-[#0F172A]">{t('agreeTerms')}</span>
            </label>
            {formErr && <AuthAlert message={formErr} />}
          </div>
        )}

        {step === 1 && (
          <div className="text-start">
            <p className="mb-2.5 text-[14px] font-bold text-[#0F172A]">{t('location')}</p>
            <ErrorBoundary>
              <Suspense
                fallback={
                  <div className="flex h-[280px] w-full items-center justify-center rounded-[16px] border border-[#E2E8F0] bg-[#F8FAFC]">
                    <AppLoadingView size={32} label={t('loading')} />
                  </div>
                }
              >
                <LazyLocationPicker
                  value={coords}
                  onChange={setCoords}
                  onLocate={useCurrentLocation}
                  locating={locating}
                />
              </Suspense>
            </ErrorBoundary>
            {coords && (
              <p dir="ltr" className="mt-2 text-start text-[13px] text-slate-600">
                {coords.lat.toFixed(4)} , {coords.lng.toFixed(4)}
              </p>
            )}
            <button
              type="button"
              disabled={locating}
              onClick={useCurrentLocation}
              className="mt-2.5 flex min-h-[44px] w-full items-center justify-center rounded-[12px] border border-primary bg-[#EFF8F8] text-[14px] font-bold text-navy transition-colors hover:bg-[#E2F2F2] focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-primary disabled:opacity-60"
            >
              {locating ? t('loading') : t('useCurrentLocation')}
            </button>
            <p className="mt-2.5 text-[13px] leading-[1.5] text-[#0F172A]">
              {t('locationPrivacyNote')}
            </p>
          </div>
        )}

        {step === 2 && (
          <div className="text-start">
            <AppField
              label={t('governorate')}
              hint={t('governorateHint')}
              value={gov}
              onChange={setGov}
              error={govErr}
            />
            <AppField
              label={t('city')}
              hint={t('cityHint')}
              value={city}
              onChange={setCity}
              error={cityErr}
            />
            <AppField
              label={t('district')}
              hint={t('districtHint')}
              value={area}
              onChange={setArea}
              error={areaErr}
            />
            <AppField
              label={t('extraDetails')}
              hint={t('extraDetailsHint')}
              value={extra}
              onChange={setExtra}
            />
            <p className="text-[13px] leading-[1.5] text-[#0F172A]">{t('addressSavedNote')}</p>
          </div>
        )}
      </div>
    </AuthScaffold>
  );
};
