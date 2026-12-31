import React, { createContext, useCallback, useContext, useEffect, useRef, useState } from 'react';

interface ToastContextValue {
  showMsg: (text: string) => void;
}

const ToastContext = createContext<ToastContextValue | null>(null);

export const ToastProvider: React.FC<{ children: React.ReactNode }> = ({ children }) => {
  const [message, setMessage] = useState<string | null>(null);
  const timerRef = useRef<number | null>(null);

  const showMsg = useCallback((text: string) => {
    setMessage(text);
    if (timerRef.current) window.clearTimeout(timerRef.current);
    timerRef.current = window.setTimeout(() => {
      setMessage(null);
      timerRef.current = null;
    }, 3000);
  }, []);

  useEffect(() => {
    return () => {
      if (timerRef.current) window.clearTimeout(timerRef.current);
    };
  }, []);

  return (
    <ToastContext.Provider value={{ showMsg }}>
      {children}
      {message && (
        <div
          role="status"
          aria-live="polite"
          className="anim-toast fixed bottom-24 left-1/2 z-[100] w-[calc(100%-32px)] max-w-[390px] rounded-lg bg-[#0F172A] px-4 py-3 text-sm font-medium text-white shadow-xl"
        >
          {message}
        </div>
      )}
    </ToastContext.Provider>
  );
};

export function useToast(): ToastContextValue {
  const ctx = useContext(ToastContext);
  if (!ctx) throw new Error('useToast must be used within ToastProvider');
  return ctx;
}
