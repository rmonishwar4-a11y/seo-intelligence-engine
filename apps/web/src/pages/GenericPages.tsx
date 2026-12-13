import { Download, ExternalLink, Plus } from 'lucide-react';
import { PageHeader, Card, Button, Select, Input } from '@/components/ui';
import { ProvenanceBadge, StatusBadge } from '@/components/Badges';

export function InternalLinksPage() {
  return (
    <>
      <PageHeader eyebrow="11 · Internal links" title="Internal link graph" description="Approve high-confidence link opportunities and identify orphan or redirect risk." actions={<Button variant="primary"><Plus size={14}/> Generate opportunities</Button>} />
      <div className="mb-4 grid gap-3 sm:grid-cols-3">{[['Orphan pages','38','warning'],['Opportunities','126','approved'],['Redirect risks','12','critical']].map(([label,value,state]) => <Card key={label} className="p-4"><p className="text-xs text-slate-400">{label}</p><div className="mt-2 flex justify-between"><span className="tabular text-xl font-bold">{value}</span><StatusBadge status={state} dot={false}/></div></Card>)}</div>
      <Card className="overflow-hidden">
        <table className="w-full text-left">
          <thead className="border-b border-slate-100 text-[10px] uppercase text-slate-400"><tr><th className="px-5 py-3">Source</th><th className="px-3 py-3">Suggested target</th><th className="px-3 py-3">Anchor</th><th className="px-5 py-3 text-right">Action</th></tr></thead>
          <tbody className="divide-y divide-slate-100">{[['/resources/technical-seo','/platform/audit','Technical SEO audit'],['/blog/ai-search','/guides/enterprise-seo','Enterprise SEO']].map((row) => <tr key={row[0]} className="text-xs"><td className="px-5 py-4 font-mono text-[11px]">{row[0]}</td><td className="px-3 py-4 font-mono text-[11px] text-slate-500">{row[1]}</td><td className="px-3 py-4">{row[2]}</td><td className="px-5 py-4 text-right"><Button size="sm" variant="primary">Approve</Button></td></tr>)}</tbody>
        </table>
      </Card>
    </>
  );
}

export function BacklinksPage() {
  return (
    <>
      <PageHeader eyebrow="13 · Backlinks" title="Backlink profile" description="Append-only backlink observations grouped by new, lost, and changed links." actions={<><Select><option>All changes</option><option>New</option><option>Lost</option></Select><Button variant="primary"><Plus size={14}/> Add provider</Button></>} />
      <div className="mb-4 flex justify-end"><ProvenanceBadge>Ahrefs mock · stale 6h · source v3</ProvenanceBadge></div>
      <Card className="overflow-hidden"><table className="w-full text-left"><thead className="border-b border-slate-100 text-[10px] uppercase text-slate-400"><tr><th className="px-5 py-3">Source domain</th><th className="px-3 py-3">Target</th><th className="px-3 py-3">Anchor</th><th className="px-3 py-3">Change</th><th className="px-5 py-3 text-right">Seen</th></tr></thead><tbody className="divide-y divide-slate-100">{[['martech.org','/blog/ai-search','AI search','NEW','Today'],['growthweekly.com','/platform','SEO platform','CHANGED','Yesterday'],['searchjournal.com','/resources','Technical audit','LOST','Dec 10']].map((row) => <tr key={row[0]} className="text-xs"><td className="px-5 py-4 font-semibold">{row[0]}</td><td className="px-3 py-4 font-mono text-[11px]">{row[1]}</td><td className="px-3 py-4 text-slate-500">{row[2]}</td><td className="px-3 py-4"><StatusBadge status={row[3].toLowerCase()} dot={false}/></td><td className="tabular px-5 py-4 text-right text-slate-400">{row[4]}</td></tr>)}</tbody></table></Card>
    </>
  );
}

export function TasksPage() {
  return (
    <>
      <PageHeader eyebrow="Workflow" title="Action tasks" description="Owners, due dates, statuses, and measured outcomes." actions={<Button variant="primary"><Plus size={14}/> Create task</Button>} />
      <Card className="overflow-hidden"><table className="w-full text-left"><thead className="border-b border-slate-100 text-[10px] uppercase text-slate-400"><tr><th className="px-5 py-3">Task</th><th className="px-3 py-3">Owner</th><th className="px-3 py-3">Due</th><th className="px-3 py-3">Status</th><th className="px-5 py-3 text-right">Outcome</th></tr></thead><tbody className="divide-y divide-slate-100">{[['Resolve canonical drift','Jamie Lee','Dec 16','in progress','12 URLs'],['Improve enterprise title','Alex M.','Dec 18','open','Target +2'],['Add comparison links','Sam K.','Dec 20','open','—']].map((row) => <tr key={row[0]} className="text-xs"><td className="px-5 py-4 font-medium">{row[0]}</td><td className="px-3 py-4">{row[1]}</td><td className="tabular px-3 py-4 text-slate-500">{row[2]}</td><td className="px-3 py-4"><StatusBadge status={row[3] === 'in progress' ? 'review' : 'open'} dot={false}/></td><td className="tabular px-5 py-4 text-right">{row[4]}</td></tr>)}</tbody></table></Card>
    </>
  );
}

export function ReportsPage() {
  return (
    <>
      <PageHeader eyebrow="Reporting" title="Reports" description="Build, schedule, and export executive SEO reports." actions={<Button variant="primary"><Plus size={14}/> New report</Button>} />
      <div className="grid gap-4 md:grid-cols-2 xl:grid-cols-3">{['Executive organic health','Technical audit summary','Content optimization progress'].map((name) => <Card key={name} className="p-5"><div className="flex items-start justify-between"><span className="text-xs font-semibold uppercase tracking-wider text-slate-400">Definition</span><ExternalLink size={14} className="text-slate-300"/></div><h2 className="mt-4 text-sm font-bold">{name}</h2><p className="mt-2 text-xs text-slate-400">Updated Dec 12 · UTC</p><div className="mt-5 flex gap-2"><Button size="sm"><Download size={13}/> CSV</Button><Button size="sm"><Download size={13}/> PDF</Button></div></Card>)}</div>
    </>
  );
}
