import { useState } from 'react';
import { Check, Filter } from 'lucide-react';
import { recommendations } from '@/fixtures';
import { PageHeader, Card, Button, Select } from '@/components/ui';
import { ProvenanceBadge, StatusBadge } from '@/components/Badges';

export default function RecommendationsPage() {
  const [approved, setApproved] = useState<string[]>([]);
  return (
    <>
      <PageHeader eyebrow="15 · Workflow" title="Recommendations" description="Prioritized actions with observed evidence separated from hypotheses." actions={<><Select><option>Priority: High to low</option><option>Impact</option></Select><Button><Filter size={14}/> Filters</Button></>} />
      <div className="space-y-3">{recommendations.map((item) => <Card key={item.id} className="p-5"><div className="flex gap-4"><span className={`mt-1 h-3 w-3 shrink-0 rounded-full ${item.impact === 'high' ? 'bg-red-500' : 'bg-amber-500'}`}/><div className="min-w-0 flex-1"><div className="flex items-start justify-between gap-3"><div><div className="flex items-center gap-2"><span className="font-mono text-[10px] text-slate-400">{item.id}</span><StatusBadge status={item.type === 'Fact' ? 'info' : 'warning'} dot={false}/></div>      <h2 className="mt-2 text-sm font-bold text-slate-900">{item.title}</h2></div><Button variant={approved.includes(item.id) ? 'secondary' : 'primary'} onClick={() => setApproved((ids) => ids.includes(item.id) ? ids : [...ids, item.id])}>{approved.includes(item.id) ? <><Check size={14}/> Approved</> : 'Approve action'}</Button></div><p className="mt-3 text-xs text-slate-500">{item.evidence}</p><div className="mt-4 flex flex-wrap gap-2"><ProvenanceBadge>rule v1.4 · source 18m ago</ProvenanceBadge><span className="rounded-md bg-slate-100 px-2 py-1 text-[10px] font-semibold capitalize">{item.impact} impact</span><span className="rounded-md bg-slate-100 px-2 py-1 text-[10px] font-semibold capitalize">{item.effort} effort</span></div></div></div></Card>)}</div>
    </>
  );
}
