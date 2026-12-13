import { useState } from 'react';
import { Download, Plus, Search } from 'lucide-react';
import { keywords } from '@/fixtures';
import { PageHeader, Card, Button, Input, Select } from '@/components/ui';
import { IntentBadge, ProvenanceBadge } from '@/components/Badges';

export default function KeywordsPage() {
  const [query, setQuery] = useState('');
  const filtered = keywords.filter((item) => item.keyword.toLowerCase().includes(query.toLowerCase()));
  return (
    <>
      <PageHeader eyebrow="03 · Research" title="Keyword intelligence" description="Observed search demand, intent, difficulty, and ranking movement." actions={<><Button><Download size={14}/> Export</Button><Button variant="primary"><Plus size={14}/> Research keywords</Button></>} />
      <div className="mb-4 flex flex-wrap gap-2">
        <div className="relative"><Search size={14} className="absolute left-3 top-3 text-slate-400" /><Input value={query} onChange={(e) => setQuery(e.target.value)} className="w-64 pl-9" placeholder="Search keywords..." /></div>
        <Select><option>All intent</option><option>Commercial</option><option>Informational</option></Select>
        <Select><option>United States</option><option>United Kingdom</option></Select>
        <div className="ml-auto"><ProvenanceBadge>Mock provider · 12m ago · en-US</ProvenanceBadge></div>
      </div>
      <Card className="overflow-hidden">
        <table className="w-full text-left">
          <thead className="border-b border-slate-100 bg-slate-50/60 text-[10px] uppercase tracking-wide text-slate-400"><tr><th className="px-5 py-3 font-semibold">Keyword</th><th className="px-3 py-3 font-semibold">Intent</th><th className="px-3 py-3 text-right font-semibold">Volume</th><th className="px-3 py-3 text-right font-semibold">Difficulty</th><th className="px-3 py-3 text-right font-semibold">Position</th><th className="px-5 py-3 text-right font-semibold">7d</th></tr></thead>
          <tbody className="divide-y divide-slate-100">
            {filtered.map((item) => (
              <tr key={item.keyword} className="text-sm hover:bg-slate-50"><td className="px-5 py-3.5 font-medium text-slate-800">{item.keyword}</td><td className="px-3 py-3.5"><IntentBadge intent={item.intent} /></td><td className="tabular px-3 py-3.5 text-right text-slate-600">{item.volume}</td><td className="tabular px-3 py-3.5 text-right"><span className={item.difficulty > 65 ? 'text-amber-600' : 'text-slate-600'}>{item.difficulty}</span></td><td className="tabular px-3 py-3.5 text-right font-semibold">{item.position}</td><td className={`tabular px-5 py-3.5 text-right font-semibold ${item.change >= 0 ? 'text-emerald-600' : 'text-red-600'}`}>{item.change >= 0 ? '+' : ''}{item.change}</td></tr>
            ))}
          </tbody>
        </table>
      </Card>
    </>
  );
}
