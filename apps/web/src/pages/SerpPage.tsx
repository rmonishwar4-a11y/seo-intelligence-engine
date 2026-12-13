import { ExternalLink, Plus } from 'lucide-react';
import { organicTrend } from '@/fixtures';
import { OrganicChart } from '@/charts/OrganicChart';
import { PageHeader, Card, Button, Select } from '@/components/ui';
import { ProvenanceBadge, StatusBadge } from '@/components/Badges';

export default function SerpPage() {
  return (
    <>
      <PageHeader eyebrow="05 · SERP intelligence" title="SERP & competitors" description="Observe snapshots, ranking movement, and competitor keyword overlap." actions={<><Select><option>Desktop · US</option><option>Mobile · US</option></Select><Button variant="primary"><Plus size={14}/> Add competitor</Button></>} />
      <div className="grid gap-4 xl:grid-cols-[1fr_320px]">
        <Card className="p-5"><div className="mb-3 flex justify-between"><div><p className="text-sm font-semibold">Average position</p><p className="mt-1 text-xs text-slate-400">Tracked set · 284 keywords</p></div><ProvenanceBadge>SERP mock · 14m ago</ProvenanceBadge></div><OrganicChart data={organicTrend.map((d) => ({ ...d, clicks: d.position * 100 }))} /></Card>
        <Card className="p-5"><p className="text-sm font-semibold">Competitors</p><div className="mt-4 space-y-3">{['clearscope.io','surferseo.com','semrush.com','marketmuse.com'].map((domain, i) => <div key={domain} className="flex items-center gap-3 border-b border-slate-100 pb-3 last:border-0"><span className="grid h-8 w-8 place-items-center rounded-lg bg-slate-100 text-xs font-bold">{i + 1}</span><div className="flex-1"><p className="text-xs font-semibold">{domain}</p><p className="mt-1 text-[10px] text-slate-400">{94 - i * 7}% overlap</p></div><ExternalLink size={13} className="text-slate-300"/></div>)}</div></Card>
      </div>
      <Card className="mt-4 p-5">
        <div className="mb-4 flex justify-between"><p className="text-sm font-semibold">Keyword gap</p><StatusBadge status="fresh"/></div>
        <div className="grid gap-2">{[
          ['seo content optimization', '8.8K', '62', 'Competitor'],
          ['enterprise seo software', '12.1K', '67', 'New'],
          ['seo audit checklist', '5.4K', '44', 'Owned'],
        ].map(([term, volume, difficulty, type]) => <div key={term} className="grid grid-cols-[1fr_100px_100px_100px] items-center rounded-lg border border-slate-100 px-4 py-3 text-xs"><span className="font-medium">{term}</span><span className="tabular text-slate-500">{volume} vol.</span><span className="tabular text-slate-500">{difficulty} KD</span><StatusBadge status={type === 'Owned' ? 'approved' : type === 'New' ? 'open' : 'warning'} /></div>)}</div>
      </Card>
    </>
  );
}
