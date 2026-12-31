import React, { useState } from 'react';
import { ApiException } from '../core/authApi';
import { useAuth } from '../core/AuthContext';
import { authErrorText } from '../core/authErrorText';
import { PasswordPolicy } from '../core/validators';
import { useI18n } from '../i18n';
import { useToast } from '../components/Toast';
import { AppField, AuthAlert, AuthScaffold, PrimaryButton } from '../components/Widgets';

const SESSION_CODES = new Set([
  'not_authenticated',
  'missing_refresh_token',
  'refresh_token_reused',
  'token_invalid',
]);

export const ChangePasswordScreen: React.FC<{
  email: string;
  onBack: () => void;
}> = ({ email, onBack }) => {
  const i18n = useI18n();
  const { t } = i18n;
  const { showMsg } = useToast();
  const auth = useAuth();

  const [current, setCurrent] = useState('');
  const [nextPass, setNextPass] = useState('');
  const [confirm, setConfirm] = useState('');
  const [currentErr, setCurrentErr] = useState<string | null>(null);
  const [nextErr, setNextErr] = useState<string | null>(null);
  const [confirmErr, setConfirmErr] = useState<string | null>(null);
  const [formErr, setFormErr] = useState<string | null>(null);
  const [busy, setBusy] = useState(false);

  const submit = async () => {
    if (busy) return;
    setFormErr(null);
    const cErr = current.length === 0 ? t('errCurrentRequired') : null;
    const nErr = PasswordPolicy.isAcceptable(nextPass, email) ? null : t('errPasswordWeak');
    const cfErr = confirm === nextPass ? null : t('errPasswordMismatch');
    setCurrentErr(cErr);
    setNextErr(nErr);
    setConfirmErr(cfErr);
    if (cErr || nErr || cfErr) return;

    setBusy(true);
    try {
      await auth.changePassword(current, nextPass);
      showMsg(t('passwordUpdated'));
      onBack();
    } catch (e) {
      if (e instanceof ApiException) {
        if (e.statusCode === 401 && !SESSION_CODES.has(e.code)) {
          setCurrentErr(t('errCurrentPassword'));
        } else {
          setFormErr(authErrorText(i18n, e));
        }
      } else {
        setFormErr(t('errGeneric'));
      }
    } finally {
      setBusy(false);
    }
  };

  return (
    <AuthScaffold title={t('changePasswordTitle')} onBack={onBack} bottom={<div />}>
      <form onSubmit={(e) => { e.preventDefault(); void submit(); }} noValidate className="pt-4">
        <AppField
          name="current-password"
          label={t('currentPassword')}
          hint={t('currentPassword')}
          obscure
          autoComplete="current-password"
          value={current}
          onChange={setCurrent}
          error={currentErr}
        />
        <AppField
          name="new-password"
          label={t('newPasswordLabel')}
          hint={t('newPasswordLabel')}
          obscure
          autoComplete="new-password"
          value={nextPass}
          onChange={setNextPass}
          error={nextErr}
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
        {formErr && <AuthAlert message={formErr} />}
        <div className="mt-4">
          <PrimaryButton
            type="submit"
            label={t('changePasswordAction')}
            loading={busy}
          />
        </div>
      </form>
    </AuthScaffold>
  );
};
