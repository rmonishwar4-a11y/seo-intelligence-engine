import { useState, type ReactNode } from 'react';
import { NavLink, useNavigate } from 'react-router-dom';
import {
  Activity, BarChart3, ChevronDown, CircleDotDashed, Files, Gauge, GitBranch,
  Globe2, LayoutDashboard, Link2, ListChecks, Menu, Network, PanelLeftClose,
  Search, Settings, Sparkles, Target, WandSparkles, X,
} from 'lucide-react';
import { projects } from '@/fixtures';
import type { Job } from '@/types';

const groups = [
  { label: 'Workspace', items: [
    { label: 'Executive overview', to: '/', icon: LayoutDashboard },
    { label: 'Projects', to: '/projects', icon: Globe2 },
  ]},
  { label: 'Discovery', items: [
    { label: 'Crawler', to: '/crawler', icon: CircleDotDashed },
    { label: 'Keywords', to: '/keywords', icon: Search },
    { label: 'Topic clusters', to: '/clusters', icon: Network },
    { label: 'SERP & competitors', to: '/serp', icon: Target },
  ]},
  { label: 'Optimization', items: [
    { label: 'Technical audits', to: '/audits', icon: Gauge },
    { label: 'On-page analyzer', to: '/onpage', icon: Files },
    { label: 'Content studio', to: '/content', icon: WandSparkles },
  ]},
  { label: 'Growth', items: [
    { label: 'Internal links', to: '/internal-links', icon: GitBranch },
    { label: 'Backlinks', to: '/backlinks', icon: Link2 },
    { label: 'Organic analytics', to: '/analytics', icon: BarChart3 },
  ]},
  { label: 'Workflow', items: [
    { label: 'Recommendations', to: '/recommendations', icon: Sparkles },
    { label: 'Action tasks', to: '/tasks', icon: ListChecks },
    { label: 'Reports', to: '/reports', icon: Activity },
  ]},
];

export function AppShell({ children, jobs }: { children: ReactNode; jobs: Job[] }) {
  const [collapsed, setCollapsed] = useState(false);
  const [mobileOpen, setMobileOpen] = useState(false);
  const [projectId, setProjectId] = useState(projects[0].id);
  const project = projects.find((item) => item.id === projectId) ?? projects[0];
  const navigate = useNavigate();
  const running = jobs.filter((job) => job.status === 'running' || job.status === 'queued');

  const sidebar = (
    <aside className={`${collapsed ? 'w-[72px]' : 'w-[248px]'} fixed inset-y-0 left-0 z-40 hidden flex-col border-r border-slate-200/90 bg-white transition-[width] duration-200 lg:flex`}>
      <div className="flex h-16 items-center justify-between px-4">
        <button onClick={() => navigate('/')} className="flex items-center gap-2.5">
          <span className="grid h-8 w-8 place-items-center rounded-lg bg-brand text-sm font-bold text-white shadow-sm">S</span>
          {!collapsed && <span className="text-sm font-bold tracking-tight text-slate-950">Searchlight</span>}
        </button>
        <button onClick={() => setCollapsed((value) => !value)} className="rounded-md p-1.5 text-slate-400 hover:bg-slate-100" aria-label="Collapse sidebar">
          <PanelLeftClose size={16} />
        </button>
      </div>

      {!collapsed && (
        <div className="px-3 pb-3">
          <button className="flex w-full items-center gap-2 rounded-lg border border-slate-200 bg-slate-50 p-2 text-left hover:bg-slate-100">
            <span className="grid h-7 w-7 place-items-center rounded-md border border-slate-200 bg-white text-[11px] font-bold text-slate-700">NL</span>
            <span className="min-w-0 flex-1">
              <span className="block truncate text-xs font-semibold text-slate-800">{project.name}</span>
              <span className="block truncate font-mono text-[10px] text-slate-400">{project.host}</span>
            </span>
            <ChevronDown size={14} className="text-slate-400" />
          </button>
        </div>
      )}

      <nav className="flex-1 overflow-y-auto px-3 pb-4">
        {groups.map((group) => (
          <div key={group.label} className="mb-4">
            {!collapsed && <p className="mb-1.5 px-2 text-[10px] font-semibold uppercase tracking-[0.12em] text-slate-400">{group.label}</p>}
            {group.items.map((item) => (
              <NavLink
                key={item.to}
                to={item.to}
                end={item.to === '/'}
                title={collapsed ? item.label : undefined}
                className={({ isActive }) => `mb-0.5 flex h-9 items-center gap-2.5 rounded-lg px-2.5 text-sm transition ${
                  isActive ? 'bg-indigo-50 font-semibold text-indigo-700' : 'text-slate-600 hover:bg-slate-50 hover:text-slate-950'
                } ${collapsed ? 'justify-center' : ''}`}
              >
                <item.icon size={16} strokeWidth={1.8} />
                {!collapsed && <span>{item.label}</span>}
              </NavLink>
            ))}
          </div>
        ))}
      </nav>

      <div className="border-t border-slate-200 p-3">
        <div className="flex items-center gap-2 rounded-lg px-2 py-1.5">
          <span className="grid h-8 w-8 place-items-center rounded-full bg-slate-900 text-xs font-bold text-white">AM</span>
          {!collapsed && (
            <div className="min-w-0 flex-1">
              <p className="truncate text-xs font-semibold text-slate-800">Alex Morgan</p>
              <p className="truncate text-[10px] text-slate-400">SEO Manager</p>
            </div>
          )}
          <Settings size={14} className="text-slate-400" />
        </div>
      </div>
    </aside>
  );

  return (
    <div className="min-h-screen bg-canvas text-slate-900">
      {sidebar}
      {mobileOpen && (
        <div className="fixed inset-0 z-50 lg:hidden">
          <button className="absolute inset-0 bg-slate-950/20" onClick={() => setMobileOpen(false)} aria-label="Close navigation" />
          <aside className="absolute inset-y-0 left-0 w-[248px] border-r border-slate-200 bg-white p-3">
            <div className="mb-4 flex items-center justify-between px-1">
              <span className="font-bold">Searchlight</span>
              <button onClick={() => setMobileOpen(false)}><X size={18} /></button>
            </div>
            {groups.flatMap((group) => group.items).map((item) => (
              <NavLink key={item.to} to={item.to} onClick={() => setMobileOpen(false)} className="flex h-10 items-center gap-3 rounded-lg px-3 text-sm text-slate-600 hover:bg-slate-50">
                <item.icon size={16} /> {item.label}
              </NavLink>
            ))}
          </aside>
        </div>
      )}

      <div className={`${collapsed ? 'lg:pl-[72px]' : 'lg:pl-[248px]'} transition-[padding] duration-200`}>
        <header className="sticky top-0 z-30 flex h-16 items-center justify-between border-b border-slate-200/90 bg-white/90 px-4 backdrop-blur-xl sm:px-6">
          <div className="flex items-center gap-2">
            <button onClick={() => setMobileOpen(true)} className="rounded-lg border border-slate-200 p-2 lg:hidden"><Menu size={16} /></button>
            <button onClick={() => document.dispatchEvent(new KeyboardEvent('keydown', { key: 'k', metaKey: true }))} className="hidden h-9 w-64 items-center gap-2 rounded-lg border border-slate-200 bg-slate-50 px-3 text-left text-sm text-slate-400 md:flex">
              <Search size={14} />
              <span className="flex-1">Search workspace</span>
              <kbd className="rounded border border-slate-200 bg-white px-1.5 py-0.5 font-mono text-[10px]">⌘K</kbd>
            </button>
          </div>
          <div className="flex items-center gap-2">
            {running.length > 0 ? (
              <button className="flex h-8 items-center gap-2 rounded-full border border-indigo-200 bg-indigo-50 px-3 text-xs font-semibold text-indigo-700">
                <span className="h-2 w-2 animate-pulse rounded-full bg-indigo-500" />
                {running.length} active
              </button>
            ) : (
              <span className="hidden h-8 items-center gap-2 rounded-full border border-slate-200 px-3 text-xs text-slate-500 sm:flex">
                <span className="h-2 w-2 rounded-full bg-emerald-500" /> All syncs fresh
              </span>
            )}
            <span className="hidden font-mono text-[10px] text-slate-400 sm:block">UTC · 21:05</span>
          </div>
        </header>
        <main className="mx-auto max-w-[1440px] p-4 sm:p-6">{children}</main>
      </div>
    </div>
  );
}
