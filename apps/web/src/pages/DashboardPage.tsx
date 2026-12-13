import { ArrowRight, CheckCircle2, Clock3, RefreshCw } from 'lucide-react';
import { OrganicChart } from '@/charts/OrganicChart';
import { issues, organicTrend, recommendations } from '@/fixtures';
import { MetricCard } from '@/components/MetricCard';
import { Card, Button, PageHeader, Select } from '@/components/ui';
import { ProvenanceBadge, StatusBadge } from '@/components/Badges';

export default function DashboardPage() {
  return (
    <>
      <PageHeader
        eyebrow="Northstar Labs / Production"
        title="Executive overview"
        description="Observed performance across organic search, technical health, and approved actions."
        actions={<><Select aria-label="Date range"><option>Last 28 days</option><option>Last 90 days</option></Select><Button variant="primary"><RefreshCw size={14} /> Sync data</Button></>}
      />

      <div className="grid gap-3 sm:grid-cols-2 xl:grid-cols-4">
        <MetricCard label="Organic clicks" value="24,890" change={12.4} caption="vs previous 28 days" delay="fresh" />
        <MetricCard label="Search visibility" value="68.4%" change={4.8} caption="weighted SERP share" delay="fresh" />
        <MetricCard label="Top 10 keywords" value="1,284" change={86} caption="183 net additions" delay="syncing" />
        <MetricCard label="Technical health" value="92" change={3} caption="average audit score" delay="fresh" />
      </div>

      <div className="mt-4 grid gap-4 xl:grid-cols-[minmax(0,1.6fr)_380px]">
        <Card className="p-5">
          <div className="mb-2 flex items-start justify-between">
            <div>
              <p className="text-sm font-semibold text-slate-900">Organic performance</p>
              <p className="mt-1 text-xs text-slate-400">Google Search Console · Queries + pages · Worldwide</p>
            </div>
            <ProvenanceBadge>GSC · synced 8m ago</ProvenanceBadge>
          </div>
          <OrganicChart data={organicTrend} />
        </Card>

        <Card>
          <div className="flex items-center justify-between border-b border-slate-100 px-5 py-4">
            <div>
              <p className="text-sm font-semibold">Action queue</p>
              <p className="mt-0.5 text-xs text-slate-400">Requires explicit approval</p>
            </div>
            <span className="tabular rounded-md bg-slate-100 px-2 py-1 text-xs font-semibold">3 open</span>
          </div>
          <div className="divide-y divide-slate-100">
            {recommendations.map((item) => (
              <button key={item.id} className="flex w-full items-start gap-3 px-5 py-3.5 text-left hover:bg-slate-50">
                <span className={`mt-1 h-2 w-2 rounded-full ${item.impact === 'high' ? 'bg-red-500' : 'bg-amber-500'}`} />
                <span className="min-w-0 flex-1">
                  <span className="block text-sm font-medium text-slate-800">{item.title}</span>
                  <span className="mt-1 flex items-center gap-2 text-[11px] text-slate-400">
                    <span className="font-mono">{item.id}</span> · {item.type}
                  </span>
                </span>
                <ArrowRight size={14} className="mt-1 text-slate-300" />
              </button>
            ))}
          </div>
        </Card>
      </div>

      <div className="mt-4 grid gap-4 xl:grid-cols-3">
        <Card className="xl:col-span-2">
          <div className="flex items-center justify-between border-b border-slate-100 px-5 py-4">
            <p className="text-sm font-semibold">Recent technical issues</p>
            <Button size="sm" variant="ghost">View audit <ArrowRight size={13} /></Button>
          </div>
          <div className="overflow-x-auto">
            <table className="w-full text-left">
              <thead><tr className="border-b border-slate-100 text-[10px] uppercase tracking-wide text-slate-400">
                <th className="px-5 py-2.5 font-semibold">Rule</th><th className="px-3 py-2.5 font-semibold">URL</th><th className="px-3 py-2.5 font-semibold">Severity</th><th className="px-5 py-2.5 font-semibold">State</th>
              </tr></thead>
              <tbody className="divide-y divide-slate-100">
                {issues.slice(0, 4).map((issue) => (
                  <tr key={issue.id} className="text-xs hover:bg-slate-50">
                    <td className="px-5 py-3 font-mono text-[11px] text-slate-600">{issue.id}</td>
                    <td className="max-w-[280px] truncate px-3 py-3 font-mono text-[11px] text-slate-500">{issue.url}</td>
                    <td className="px-3 py-3"><StatusBadge status={issue.severity} /></td>
                    <td className="px-5 py-3"><StatusBadge status={issue.status} /></td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        </Card>
        <Card className="p-5">
          <p className="text-sm font-semibold">Data freshness</p>
          <div className="mt-4 space-y-4">
            {[
              ['Crawler', 'Completed 18m ago', 'fresh'],
              ['Search Console', 'Synced 8m ago', 'fresh'],
              ['SERP provider', 'Fetching snapshot', 'syncing'],
              ['Backlink provider', 'Delayed 6h', 'stale'],
            ].map(([name, time, state]) => (
              <div key={name} className="flex items-center gap-3">
                {state === 'fresh' ? <CheckCircle2 size={16} className="text-emerald-500" /> : state === 'syncing' ? <RefreshCw size={16} className="animate-spin text-blue-500" /> : <Clock3 size={16} className="text-amber-500" />}
                <div className="flex-1"><p className="text-xs font-medium text-slate-700">{name}</p><p className="mt-0.5 text-[11px] text-slate-400">{time}</p></div>
                <StatusBadge status={state} dot={false} />
              </div>
            ))}
          </div>
        </Card>
      </div>
    </>
  );
}
