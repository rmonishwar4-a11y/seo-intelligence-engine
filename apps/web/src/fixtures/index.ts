export const projects = [
  { id: 'demo', name: 'Northstar Labs', host: 'northstar-labs.com', environment: 'Production' },
  { id: 'acme', name: 'Acme Cloud', host: 'acme.cloud', environment: 'Production' },
];

export const organicTrend = [
  { date: 'Oct 20', clicks: 18240, impressions: 298000, position: 8.8 },
  { date: 'Oct 27', clicks: 19380, impressions: 314000, position: 8.5 },
  { date: 'Nov 03', clicks: 20520, impressions: 326000, position: 8.2 },
  { date: 'Nov 10', clicks: 21480, impressions: 338000, position: 7.9 },
  { date: 'Nov 17', clicks: 23140, impressions: 351000, position: 7.6 },
  { date: 'Nov 24', clicks: 24890, impressions: 372000, position: 7.3 },
];

export const keywords = [
  { keyword: 'enterprise seo platform', intent: 'commercial', volume: '12.1K', difficulty: 67, position: 8, change: 3 },
  { keyword: 'technical seo audit', intent: 'commercial', volume: '9.9K', difficulty: 54, position: 4, change: 2 },
  { keyword: 'seo content workflow', intent: 'informational', volume: '6.6K', difficulty: 48, position: 12, change: -4 },
  { keyword: 'keyword clustering tool', intent: 'commercial', volume: '4.8K', difficulty: 61, position: 6, change: 5 },
  { keyword: 'google search console api', intent: 'informational', volume: '22.2K', difficulty: 72, position: 15, change: 1 },
];

export const issues = [
  { id: 'TITLE-001', url: '/platform/enterprise', severity: 'critical', status: 'open', detail: 'Title is 81 characters', age: '18m' },
  { id: 'CANON-002', url: '/solutions/seo', severity: 'warning', status: 'acknowledged', detail: 'Canonical points to staging', age: '2h' },
  { id: 'META-003', url: '/resources/guides', severity: 'warning', status: 'fixed', detail: 'Meta description is truncated', age: '1d' },
  { id: 'H1-004', url: '/blog/ai-search', severity: 'info', status: 'open', detail: 'Page contains 3 H1 elements', age: '3d' },
];

export const recommendations = [
  { id: 'REC-184', title: 'Improve commercial page title relevance', impact: 'high', effort: 'low', type: 'Fact', evidence: '4 pages rank 2–5 positions higher', status: 'open' },
  { id: 'REC-182', title: 'Add internal links from comparison guides', impact: 'high', effort: 'medium', type: 'Hypothesis', evidence: 'Similar clusters show 18% higher crawl depth', status: 'open' },
  { id: 'REC-176', title: 'Resolve canonical drift on solution pages', impact: 'medium', effort: 'low', type: 'Fact', evidence: '12 URLs point outside the canonical host', status: 'open' },
];
