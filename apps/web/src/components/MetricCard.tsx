import { ArrowDownRight, ArrowUpRight } from 'lucide-react';
import { Card } from './ui';

export function MetricCard({
  label,
  value,
  change,
  caption,
  delay,
}: {
  label: string;
  value: string;
  change?: number;
  caption: string;
  delay?: 'fresh' | 'syncing' | 'stale';
}) {
  const positive = (change ?? 0) >= 0;
  return (
    <Card className="p-4">
      <div className="flex items-center justify-between">
        <p className="text-xs font-medium text-slate-500">{label}</p>
        {delay && (
          <span className={`h-2 w-2 rounded-full ${delay === 'fresh' ? 'bg-emerald-500' : delay === 'syncing' ? 'animate-pulse bg-blue-500' : 'bg-amber-500'}`} />
        )}
      </div>
      <div className="mt-2 flex items-end justify-between gap-2">
        <p className="tabular text-[25px] font-bold tracking-tight text-slate-950">{value}</p>
        {change !== undefined && (
          <span className={`mb-1 inline-flex items-center text-xs font-semibold ${positive ? 'text-emerald-600' : 'text-red-600'}`}>
            {positive ? <ArrowUpRight size={13} /> : <ArrowDownRight size={13} />}
            {Math.abs(change)}%
          </span>
        )}
      </div>
      <p className="mt-1 text-[11px] text-slate-400">{caption}</p>
    </Card>
  );
}
