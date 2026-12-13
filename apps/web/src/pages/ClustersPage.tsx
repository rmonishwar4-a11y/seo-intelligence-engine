import { Network, Pencil } from 'lucide-react';
import { PageHeader, Card, Button, Select } from '@/components/ui';
import { IntentBadge, ProvenanceBadge } from '@/components/Badges';

export default function ClustersPage() {
  const clusters = [
    { name: 'Enterprise SEO Platform', terms: 42, share: 18.4, status: 'Primary', keywords: ['enterprise seo platform', 'seo software', 'seo platform'] },
    { name: 'Technical SEO Audits', terms: 31, share: 14.7, status: 'Primary', keywords: ['technical seo audit', 'crawl audit', 'site audit'] },
    { name: 'Content Operations', terms: 28, share: 11.2, status: 'Opportunity', keywords: ['seo content workflow', 'content briefs', 'ai seo'] },
  ];
  return (
    <>
      <PageHeader eyebrow="04 · Clustering" title="Topic clusters" description="Review semantic topic groups and manually adjust membership." actions={<><Select><option>All clusters</option><option>Primary</option></Select><Button variant="primary">Run clustering</Button></>} />
      <div className="mb-4 flex justify-end"><ProvenanceBadge>model v2.1 · mock embedding · 26m ago</ProvenanceBadge></div>
      <div className="grid gap-4 md:grid-cols-2 xl:grid-cols-3">
        {clusters.map((cluster) => (
          <Card key={cluster.name} className="p-5">
            <div className="flex items-start justify-between"><span className="grid h-9 w-9 place-items-center rounded-lg bg-indigo-50 text-brand"><Network size={17}/></span><Button variant="ghost" size="sm"><Pencil size={13}/></Button></div>
            <h2 className="mt-4 text-sm font-bold">{cluster.name}</h2>
            <div className="mt-3 flex items-center gap-2"><span className="tabular text-xs text-slate-500">{cluster.terms} keywords</span><span className="h-1 w-1 rounded-full bg-slate-300"/><span className="tabular text-xs font-semibold text-emerald-600">{cluster.share}% visibility</span></div>
            <div className="mt-5 space-y-2">{cluster.keywords.map((keyword, index) => <div key={keyword} className="flex items-center justify-between rounded-lg border border-slate-100 px-3 py-2"><span className="text-xs text-slate-700">{keyword}</span><IntentBadge intent={index === 1 ? 'informational' : 'commercial'} /></div>)}</div>
          </Card>
        ))}
      </div>
    </>
  );
}
