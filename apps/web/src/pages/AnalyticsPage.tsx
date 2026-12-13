import { OrganicChart } from '@/charts/OrganicChart';
import { organicTrend } from '@/fixtures';
import { PageHeader, Card, Button, Select } from '@/components/ui';
import { MetricCard } from '@/components/MetricCard';
import { ProvenanceBadge, StatusBadge } from '@/components/Badges';

export default function AnalyticsPage() {
  return (
    <>
      <PageHeader eyebrow="12–14 · Organic analytics" title="Organic search" description="Search Console observations with explicit date, locale, and device context." actions={<><Select><option>All devices</option><option>Desktop</option><option>Mobile</option></Select><Select><option>Worldwide</option><option>United States</option></Select><Button variant="primary">Sync property</Button></>} />
      <div className="grid gap-3 sm:grid-cols-2 xl:grid-cols-4"><MetricCard label="Clicks" value="24,890" change={12.4} caption="Nov 28 – Dec 12" delay="fresh"/><MetricCard label="Impressions" value="372K" change={8.1} caption="Nov 28 – Dec 12" delay="fresh"/><MetricCard label="CTR" value="6.69%" change={1.2} caption="Calculated metric" delay="fresh"/><MetricCard label="Average position" value="7.3" change={-8.4} caption="Lower is better" delay="stale"/></div>
      <Card className="mt-4 p-5"><div className="mb-3 flex items-start justify-between"><div><p className="text-sm font-semibold">Clicks over time</p><p className="mt-1 text-xs text-slate-400">Google Search Console · Web · en-US · Worldwide</p></div><div className="flex gap-2"><StatusBadge status="fresh"/><ProvenanceBadge>GSC · 8m ago</ProvenanceBadge></div></div><OrganicChart data={organicTrend}/></Card>
    </>
  );
}
