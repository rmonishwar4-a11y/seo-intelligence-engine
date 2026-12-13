import { useState } from 'react';
import { Check, ChevronDown, History, Send, Sparkles } from 'lucide-react';
import { PageHeader, Card, Button, Select } from '@/components/ui';
import { ProvenanceBadge, StatusBadge } from '@/components/Badges';

export default function ContentPage() {
  const [approved, setApproved] = useState(false);
  const [publishConfirm, setPublishConfirm] = useState(false);
  return (
    <>
      <PageHeader eyebrow="08–10 · Content studio" title="Enterprise SEO platform" description="Brief, draft, review, and optimization workspace." actions={<><Select><option>Brief v4</option><option>Brief v3</option></Select><StatusBadge status={approved ? 'approved' : 'review'} /><Button variant="primary" onClick={() => setApproved(true)}><Check size={14}/> Approve</Button><Button variant="danger" onClick={() => setPublishConfirm(true)}><Send size={14}/> Publish</Button></>} />
      <div className="grid min-h-[620px] gap-4 xl:grid-cols-[260px_minmax(420px,1fr)_300px]">
        <Card className="overflow-hidden">
          <div className="border-b border-slate-100 p-4"><p className="text-xs font-semibold">Brief structure</p><p className="mt-1 text-[10px] text-slate-400">Draft · 1,842 words target</p></div>
          {['Introduction','What is an enterprise SEO platform?','Core capabilities','Implementation workflow','Choosing a platform','Conclusion'].map((section, i) => <button key={section} className={`flex w-full items-center gap-2 border-b border-slate-100 px-4 py-3 text-left text-xs ${i === 1 ? 'bg-indigo-50 font-semibold text-indigo-700' : 'text-slate-600 hover:bg-slate-50'}`}><span className="tabular text-[10px] text-slate-400">{i + 1}</span>{section}</button>)}
        </Card>
        <Card className="overflow-hidden">
          <div className="flex items-center justify-between border-b border-slate-100 px-5 py-3"><div className="flex items-center gap-2"><span className="text-xs font-semibold">Draft editor</span><StatusBadge status="draft" dot={false}/></div><div className="flex gap-1"><Button size="sm" variant="ghost"><History size={13}/> v4</Button><Button size="sm" variant="ghost"><ChevronDown size={13}/></Button></div></div>
          <article className="prose max-w-none px-8 py-7 text-sm leading-7 text-slate-700">
            <h1 className="text-2xl font-bold text-slate-950">How to Evaluate an Enterprise SEO Platform</h1>
            <h2 className="mt-5 text-lg font-bold text-slate-900">What is an enterprise SEO platform?</h2>
            <p>An enterprise SEO platform is a centralized system for researching opportunities, monitoring performance, prioritizing technical fixes, and coordinating content at scale.</p>
            <h2 className="mt-5 text-lg font-bold text-slate-900">Core capabilities</h2>
            <p>Look for tenant-level access controls, crawl reliability, keyword and SERP evidence, explainable recommendations, and approval workflows that preserve human accountability.</p>
          </article>
        </Card>
        <Card className="p-4">
          <div className="flex items-center justify-between"><p className="text-xs font-semibold">Optimization inspector</p><StatusBadge status="fresh" dot={false}/></div>
          <p className="mt-5 tabular text-4xl font-bold">84</p><p className="mt-1 text-[10px] text-slate-400">weighted rubric score</p>
          <div className="mt-5 space-y-4">{[['Keyword coverage',92],['Search intent',88],['Readability',81],['Structure',76],['Topical depth',84],['Internal links',68]].map(([label,score]) => <div key={String(label)}><div className="mb-1.5 flex justify-between text-[11px]"><span>{label}</span><span className="tabular font-semibold">{score}</span></div><div className="h-1.5 rounded-full bg-slate-100"><div className="h-full rounded-full bg-brand" style={{width:`${score}%`}}/></div></div>)}</div>
          <div className="mt-5 rounded-lg border border-amber-200 bg-amber-50 p-3"><div className="flex gap-2"><Sparkles size={14} className="mt-0.5 text-amber-600"/><div><p className="text-xs font-semibold text-amber-900">AI suggestion</p><p className="mt-1 text-[11px] leading-4 text-amber-800">Add an internal link to the crawl workflow guide.</p></div></div></div>
          <div className="mt-4"><ProvenanceBadge>openai · mock · prompt 1.0.0</ProvenanceBadge></div>
        </Card>
      </div>
      {publishConfirm && <div className="fixed inset-0 z-50 grid place-items-center bg-slate-950/20 p-4"><Card className="w-full max-w-sm p-5"><h2 className="text-base font-bold">Confirm external publishing</h2><p className="mt-2 text-sm leading-6 text-slate-500">This draft must be approved and will trigger an external CMS action only after confirmation.</p><div className="mt-5 flex justify-end gap-2"><Button onClick={() => setPublishConfirm(false)}>Cancel</Button><Button variant="danger" onClick={() => setPublishConfirm(false)} disabled={!approved}>Publish to CMS</Button></div></Card></div>}
    </>
  );
}
