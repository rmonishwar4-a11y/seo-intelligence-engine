import { Search } from 'lucide-react';
import { PageHeader, Card, Button, Input } from '@/components/ui';
import { ProvenanceBadge, StatusBadge } from '@/components/Badges';

export default function OnpagePage() {
  const factors = [
    ['Title relevance', 92], ['Search intent', 88], ['Heading structure', 76], ['Topical coverage', 84], ['Internal links', 68],
  ];
  return (
    <>
      <PageHeader eyebrow="07 · On-page" title="Page analyzer" description="Observed page elements and deterministic factor scoring." actions={<Button variant="primary">Analyze page</Button>} />
      <div className="mb-4 flex gap-2"><div className="relative flex-1"><Search size={14} className="absolute left-3 top-3 text-slate-400"/><Input className="w-full pl-9" defaultValue="https://northstar-labs.com/platform/enterprise"/></div></div>
      <div className="grid gap-4 xl:grid-cols-[minmax(0,1fr)_320px]">
        <Card className="p-5"><div className="mb-5 flex items-start justify-between"><div><p className="text-xs text-slate-400">Analyzed URL</p><p className="mt-1 font-mono text-xs text-slate-600">/platform/enterprise</p></div><ProvenanceBadge>rule v1.4 · fetched 18m ago</ProvenanceBadge></div><div className="space-y-5">{factors.map(([factor, score]) => <div key={String(factor)}><div className="mb-2 flex justify-between text-xs"><span className="font-medium">{factor}</span><span className="tabular font-bold">{score}</span></div><div className="h-2 rounded-full bg-slate-100"><div className="h-full rounded-full bg-brand" style={{width: `${score}%`}}/></div></div>)}</div></Card>
        <Card className="p-5"><div className="flex items-center justify-between"><p className="text-sm font-semibold">On-page score</p><StatusBadge status="fresh"/></div><p className="mt-5 tabular text-5xl font-bold tracking-tight">84</p><p className="mt-1 text-xs text-slate-400">out of 100 · rubric v1.0</p><div className="mt-6 space-y-3 border-t border-slate-100 pt-5">{[['Status','200'],['Canonical','Present'],['H1','1'],['Indexability','Index']].map(([k,v]) => <div key={k} className="flex justify-between text-xs"><span className="text-slate-400">{k}</span><span className="font-mono">{v}</span></div>)}</div></Card>
      </div>
    </>
  );
}
