import { useState } from 'react';
import { Pause, Play, RefreshCw, Settings2 } from 'lucide-react';
import { PageHeader, Card, Button, Input, Select } from '@/components/ui';
import { StatusBadge } from '@/components/Badges';

export default function CrawlerPage() {
  const [running, setRunning] = useState(false);
  return (
    <>
      <PageHeader eyebrow="02 · Crawl" title="Crawler" description="Inspect crawl scope, run progress, and page inventory." actions={<><Button variant="secondary"><Settings2 size={14} /> Policy</Button><Button variant="primary" onClick={() => setRunning((v) => !v)}>{running ? <Pause size={14}/> : <Play size={14}/>} {running ? 'Pause crawl' : 'Start crawl'}</Button></>} />
      <div className="grid gap-4 xl:grid-cols-[260px_minmax(0,1fr)]">
        <Card className="p-4">
          <p className="text-xs font-semibold uppercase tracking-wider text-slate-400">Crawl policy</p>
          <div className="mt-4 space-y-4">
            <label><span className="mb-1 block text-xs text-slate-500">Scope</span><Select className="w-full"><option>Host only</option><option>Domain</option><option>Allowlist</option></Select></label>
            <label><span className="mb-1 block text-xs text-slate-500">Max depth</span><Input className="w-full" type="number" defaultValue="3" /></label>
            <label><span className="mb-1 block text-xs text-slate-500">Concurrency</span><Input className="w-full" type="number" defaultValue="4" /></label>
            <label><span className="mb-1 block text-xs text-slate-500">Rate limit / second</span><Input className="w-full" type="number" defaultValue="2" /></label>
            <label className="flex items-center gap-2 text-xs text-slate-600"><input type="checkbox" defaultChecked /> Respect robots.txt</label>
          </div>
        </Card>
        <Card>
          <div className="flex items-center justify-between border-b border-slate-100 px-5 py-4">
            <div><p className="text-sm font-semibold">Latest crawl</p><p className="mt-1 font-mono text-[10px] text-slate-400">CRAWL-8D91 · 18 minutes ago</p></div>
            <StatusBadge status={running ? 'syncing' : 'completed'} />
          </div>
          <div className="p-5">
            <div className="mb-5 grid grid-cols-2 gap-3 sm:grid-cols-4">
              {[['Pages', '4,286'], ['Errors', '42'], ['Depth', '3'], ['Duration', '18m']].map(([label, value]) => <div key={label} className="rounded-lg border border-slate-100 bg-slate-50 p-3"><p className="tabular text-lg font-bold">{value}</p><p className="text-[10px] text-slate-400">{label}</p></div>)}
            </div>
            <div className="mb-2 flex items-center justify-between text-xs"><span className="font-medium">Crawl progress</span><span className="tabular text-slate-500">{running ? '68%' : '100%'}</span></div>
            <div className="h-1.5 overflow-hidden rounded-full bg-slate-100"><div className={`h-full rounded-full bg-brand transition-all ${running ? 'w-[68%]' : 'w-full'}`} /></div>
            {['/', '/pricing', '/platform/enterprise', '/resources/guides/technical-seo', '/blog/ai-search'].map((url) => (
              <div key={url} className="flex items-center justify-between border-b border-slate-100 py-3 last:border-0"><span className="font-mono text-xs text-slate-600">{url}</span><span className="text-xs text-emerald-600">200</span></div>
            ))}
          </div>
        </Card>
      </div>
    </>
  );
}
