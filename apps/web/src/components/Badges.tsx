import type { ReactNode } from 'react';
import { cn } from './ui';

export function StatusBadge({ status, dot = true }: { status: string; dot?: boolean }) {
  const colors: Record<string, string> = {
    fresh: 'bg-emerald-50 text-emerald-700 ring-emerald-600/10',
    syncing: 'bg-blue-50 text-blue-700 ring-blue-600/10',
    stale: 'bg-amber-50 text-amber-700 ring-amber-600/10',
    open: 'bg-slate-100 text-slate-700 ring-slate-500/10',
    approved: 'bg-emerald-50 text-emerald-700 ring-emerald-600/10',
    draft: 'bg-slate-100 text-slate-600 ring-slate-500/10',
    review: 'bg-violet-50 text-violet-700 ring-violet-600/10',
    fixed: 'bg-emerald-50 text-emerald-700 ring-emerald-600/10',
    critical: 'bg-red-50 text-red-700 ring-red-600/10',
    warning: 'bg-amber-50 text-amber-700 ring-amber-600/10',
    info: 'bg-sky-50 text-sky-700 ring-sky-600/10',
  };
  return (
    <span className={cn('inline-flex items-center gap-1.5 rounded-full px-2 py-1 text-[11px] font-semibold ring-1 ring-inset', colors[status] ?? 'bg-slate-100 text-slate-700')}>
      {dot && <span className="h-1.5 w-1.5 rounded-full bg-current opacity-80" />}
      {status}
    </span>
  );
}

export function IntentBadge({ intent }: { intent: string }) {
  const colors: Record<string, string> = {
    informational: 'bg-sky-50 text-sky-700',
    navigational: 'bg-violet-50 text-violet-700',
    commercial: 'bg-amber-50 text-amber-700',
    transactional: 'bg-emerald-50 text-emerald-700',
  };
  return <span className={cn('rounded-md px-2 py-1 text-[11px] font-semibold capitalize', colors[intent] ?? 'bg-slate-100 text-slate-600')}>{intent}</span>;
}

export function ProvenanceBadge({ children }: { children: ReactNode }) {
  return (
    <span className="inline-flex items-center rounded-md border border-slate-200 bg-slate-50 px-2 py-1 font-mono text-[10px] text-slate-500">
      {children}
    </span>
  );
}
