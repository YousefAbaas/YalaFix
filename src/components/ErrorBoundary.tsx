import React from 'react';
import { AlertTriangle, RefreshCw, RotateCcw } from 'lucide-react';

interface ErrorBoundaryProps {
  children: React.ReactNode;
  onError?: (error: Error, info: React.ErrorInfo) => void;
  onReset?: () => void;
  fallback?: (args: { error: Error; reset: () => void; reload: () => void }) => React.ReactNode;
}

interface ErrorBoundaryState {
  error: Error | null;
}

function isChunkLoadError(error: Error): boolean {
  const message = `${error.name} ${error.message}`.toLowerCase();
  return (
    message.includes('loading chunk') ||
    message.includes('failed to fetch dynamically imported module') ||
    message.includes('importing a module script failed') ||
    message.includes('chunkloaderror')
  );
}

function readIsRtl(): boolean {
  if (typeof document === 'undefined') return true;
  if (document.documentElement.dir) return document.documentElement.dir === 'rtl';
  return document.documentElement.lang?.toLowerCase().startsWith('ar') ?? true;
}

export class ErrorBoundary extends React.Component<ErrorBoundaryProps, ErrorBoundaryState> {
  state: ErrorBoundaryState = { error: null };

  static getDerivedStateFromError(error: Error): ErrorBoundaryState {
    return { error };
  }

  componentDidCatch(error: Error, info: React.ErrorInfo): void {
    console.error('[YalaFix ErrorBoundary]', error, info.componentStack);
    this.props.onError?.(error, info);
  }

  private readonly reset = (): void => {
    this.setState({ error: null });
    this.props.onReset?.();
  };

  private readonly reload = (): void => {
    if (typeof window !== 'undefined') {
      window.location.reload();
    }
  };

  render(): React.ReactNode {
    const { error } = this.state;
    if (!error) return this.props.children;

    if (this.props.fallback) {
      return this.props.fallback({ error, reset: this.reset, reload: this.reload });
    }

    const isRtl = readIsRtl();
    const isChunk = isChunkLoadError(error);

    const copy = isRtl
      ? {
          title: isChunk ? 'تعذّر تحميل هذه الصفحة' : 'حدث خطأ غير متوقع',
          body: isChunk
            ? 'تحقق من اتصال الإنترنت أو أعد تحميل التطبيق للحصول على أحدث نسخة.'
            : 'واجه التطبيق مشكلة غير متوقعة أثناء عرض هذه الشاشة. يمكنك المحاولة مجدداً أو إعادة تحميل التطبيق.',
          retry: 'إعادة المحاولة',
          reload: 'إعادة تحميل التطبيق',
        }
      : {
          title: isChunk ? 'Unable to load this screen' : 'Something went wrong',
          body: isChunk
            ? 'Check your internet connection or reload the app to load the latest version.'
            : 'An unexpected error occurred while displaying this screen. You can retry or reload the app.',
          retry: 'Try again',
          reload: 'Reload app',
        };

    return (
      <div
        role="alert"
        dir={isRtl ? 'rtl' : 'ltr'}
        className="app-viewport flex min-h-dvh flex-col items-center justify-center bg-[#F2F2F7] px-6 py-10"
      >
        <div className="w-full max-w-[360px] rounded-[20px] border border-[#E5E7EB] bg-white p-6 text-center shadow-sm">
          <div className="mx-auto flex h-14 w-14 items-center justify-center rounded-full bg-[#FFE9EC] text-[#DC2626]">
            <AlertTriangle size={28} aria-hidden="true" />
          </div>
          <h1 className="mt-4 text-[20px] font-extrabold text-[#183065]">{copy.title}</h1>
          <p className="mt-2 text-[14px] leading-[1.6] text-[#475569]">{copy.body}</p>

          <div className="mt-6 flex flex-col gap-2.5">
            <button
              type="button"
              onClick={this.reset}
              className="press-scale flex h-[48px] w-full items-center justify-center gap-2 rounded-[12px] bg-[#254A9B] px-4 text-[15px] font-bold text-white"
            >
              <RotateCcw size={18} aria-hidden="true" />
              <span>{copy.retry}</span>
            </button>
            <button
              type="button"
              onClick={this.reload}
              className="press-scale flex h-[46px] w-full items-center justify-center gap-2 rounded-[12px] border border-[#254A9B] bg-[#F1F3F8] px-4 text-[14px] font-bold text-[#1E3C7E]"
            >
              <RefreshCw size={17} aria-hidden="true" />
              <span>{copy.reload}</span>
            </button>
          </div>
        </div>
      </div>
    );
  }
}
