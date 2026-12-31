import React, { createContext, useCallback, useContext, useEffect, useMemo, useState } from 'react';
import { AuthApi, type AuthUser, defaultAuthApi } from './authApi';

export interface AuthContextValue {
  api: AuthApi;
  user: AuthUser | null;
  isAuthenticated: boolean;
  isRestoring: boolean;
  login: (email: string, password: string) => Promise<AuthUser>;
  registerCustomer: (fullName: string, email: string, password: string) => Promise<void>;
  requestEmailVerification: (email: string) => Promise<void>;
  confirmEmailVerification: (email: string, code: string) => Promise<void>;
  requestPasswordReset: (email: string) => Promise<void>;
  resetPassword: (email: string, code: string, newPassword: string) => Promise<void>;
  changePassword: (currentPassword: string, newPassword: string) => Promise<void>;
  refreshProfile: (options?: { signal?: AbortSignal; force?: boolean }) => Promise<AuthUser | null>;
  logout: () => Promise<void>;
  logoutAll: () => Promise<void>;
}

const AuthContext = createContext<AuthContextValue | null>(null);

export const AuthProvider: React.FC<{
  children: React.ReactNode;
  api?: AuthApi;
}> = ({ children, api = defaultAuthApi }) => {
  const [user, setUser] = useState<AuthUser | null>(() => api.restoreSession());
  const isRestoring = false;

  useEffect(() => {
    api.setSessionClearedListener(() => {
      setUser(null);
    });
    return () => {
      api.setSessionClearedListener(undefined);
    };
  }, [api]);

  const login = useCallback(
    async (email: string, password: string): Promise<AuthUser> => {
      const authenticated = await api.login(email, password);
      setUser(authenticated);
      return authenticated;
    },
    [api],
  );

  const registerCustomer = useCallback(
    async (fullName: string, email: string, password: string): Promise<void> => {
      await api.registerCustomer(fullName, email, password);
    },
    [api],
  );

  const requestEmailVerification = useCallback(
    async (email: string): Promise<void> => {
      await api.requestEmailVerification(email);
    },
    [api],
  );

  const confirmEmailVerification = useCallback(
    async (email: string, code: string): Promise<void> => {
      await api.confirmEmailVerification(email, code);
    },
    [api],
  );

  const requestPasswordReset = useCallback(
    async (email: string): Promise<void> => {
      await api.requestPasswordReset(email);
    },
    [api],
  );

  const resetPassword = useCallback(
    async (email: string, code: string, newPassword: string): Promise<void> => {
      await api.resetPassword(email, code, newPassword);
    },
    [api],
  );

  const changePassword = useCallback(
    async (currentPassword: string, newPassword: string): Promise<void> => {
      await api.changePassword(currentPassword, newPassword);
    },
    [api],
  );

  const refreshProfile = useCallback(
    async (options?: { signal?: AbortSignal; force?: boolean }): Promise<AuthUser | null> => {
      const fresh = await api.fetchProfile(options);
      if (fresh) {
        setUser((prev) =>
          prev &&
          prev.id === fresh.id &&
          prev.email === fresh.email &&
          prev.role === fresh.role &&
          prev.fullName === fresh.fullName
            ? prev
            : fresh,
        );
      }
      return fresh;
    },
    [api],
  );

  const logout = useCallback(async (): Promise<void> => {
    try {
      await api.logout();
    } finally {
      setUser(null);
    }
  }, [api]);

  const logoutAll = useCallback(async (): Promise<void> => {
    await api.logoutAll();
    setUser(null);
  }, [api]);

  const value = useMemo<AuthContextValue>(
    () => ({
      api,
      user,
      isAuthenticated: user !== null,
      isRestoring,
      login,
      registerCustomer,
      requestEmailVerification,
      confirmEmailVerification,
      requestPasswordReset,
      resetPassword,
      changePassword,
      refreshProfile,
      logout,
      logoutAll,
    }),
    [
      api,
      user,
      isRestoring,
      login,
      registerCustomer,
      requestEmailVerification,
      confirmEmailVerification,
      requestPasswordReset,
      resetPassword,
      changePassword,
      refreshProfile,
      logout,
      logoutAll,
    ],
  );

  return <AuthContext.Provider value={value}>{children}</AuthContext.Provider>;
};

export function useAuth(): AuthContextValue {
  const ctx = useContext(AuthContext);
  if (!ctx) throw new Error('useAuth must be used within AuthProvider');
  return ctx;
}
