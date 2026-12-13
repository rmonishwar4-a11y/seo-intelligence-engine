import { useState } from 'react';
import { Filter, RefreshCw, X } from 'lucide-react';
import { issues } from '@/fixtures';
import { PageHeader, Card, Button, Select } from '@/components/ui';
import { StatusBadge } from '@/components/Badges';

export default function AuditsPage() {
  const [selected, setSelected] = useState<(typeof issues)[number] | null>(null);
  return (
    <>
      <PageHeader eyebrow="06 · Diagnostics" title="Technical audit" description="Deterministic crawl-linked findings with rule provenance." actions={<><Button><Filter size={14}/> Filters</Button><Button variant="primary"><RefreshCw size={14}/> Run audit</Button></>} />
      <div className="mb-4 grid grid-cols-2 gap-3 md:grid-cols-4">{[['Score','92','+3'],['Issues','42','-8'],['Critical','4','-2'],['Fixed','116','+18']].map(([label,value,change]) => <Card key={label} className="p-4"><p className="text-xs text-slate-400">{label}</p><div className="mt-1 flex items-end justify-between"><span className="tabular text-xl font-bold">{value}</span><span className="tabular text-xs font-semibold text-emerald-600">{change}</span></div></Card>)}</div>
      <Card className="overflow-hidden">
        <div className="flex flex-wrap gap-2 border-b border-slate-100 p-3"><Select><option>All severity</option><option>Critical</option></Select><Select><option>All status</option><option>Open</option></Select><Select><option>All rule IDs</option></Select></div>
        <table className="w-full text-left"><thead className="border-b border-slate-100 text-[10px] uppercase tracking-wide text-slate-400"><tr><th className="px-5 py-3">Rule</th><th className="px-3 py-3">URL</th><th className="px-3 py-3">Severity</th><th className="px-3 py-3">Status</th><th className="px-5 py-3 text-right">Age</th></tr></thead><tbody className="divide-y divide-slate-100">{issues.map((issue) => <tr key={issue.id} onClick={() => setSelected(issue)} className="cursor-pointer text-xs hover:bg-slate-50"><td className="px-5 py-3.5 font-mono text-[11px]">{issue.id}</td><td className="max-w-[360px] truncate px-3 py-3.5 font-mono text-[11px] text-slate-500">{issue.url}</td><td className="px-3 py-3.5"><StatusBadge status={issue.severity}/></td><td className="px-3 py-3.5"><StatusBadge status={issue.status}/></td><td className="tabular px-5 py-3.5 text-right text-slate-400">{issue.age}</td></tr>)}</tbody></table>
      </Card>
      {selected && <div className="fixed inset-0 z-50 flex justify-end bg-slate-950/20"><aside className="h-full w-full max-w-md overflow-y-auto border-l border-slate-200 bg-white p-6 shadow-2xl"><div className="flex items-start justify-between"><div><p className="font-mono text-xs text-brand">{selected.id}</p><h2 className="mt-2 text-lg font-bold">{selected.detail}</h2></div><button onClick={() => setSelected(null)} className="rounded-md p-2 hover:bg-slate-100"><X size={16}/></button></div><div className="mt-6 space-y-4"><Card className="p-4"><p className="text-xs text-slate-400">Evidence</p><dl className="mt-3 space-y-2 text-xs"><div className="flex justify-between"><dt>Status code</dt><dd className="font-mono">200</dd></div><div className="flex justify-between"><dt>Canonical</dt><dd className="max-w-[220px] truncate font-mono">{selected.url}</dd></div><div className="flex justify-between"><dt>Robots</dt><dd className="font-mono">index, follow</dd></div></dl></Card><Card className="p-4"><p className="text-xs text-slate-400">Status history</p><div className="mt-3 space-y-3"><div className="flex gap-3"><span className="mt-1 h-2 w-2 rounded-full bg-red-500"/><div><p className="text-xs">Open</p><p className="text-[10px] text-slate-400">Detected by rule v1.4 · {selected.age}</p></div></div></div></Card><div className="flex gap-2"><Button className="flex-1">Acknowledge</Button><Button variant="primary" className="flex-1">Mark fixed</Button></div></div></aside></div>}
    </>
  );
}
