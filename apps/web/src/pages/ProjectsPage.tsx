
import { useEffect, useState } from 'react';
import { Globe2, Plus, ShieldCheck } from 'lucide-react';
import { getProjects, createProject } from '@/api/projects';
import type { Project } from '@/types';
import { PageHeader, Card, Button, Input, Select } from '@/components/ui';
import { StatusBadge } from '@/components/Badges';

export default function ProjectsPage() {
  const [wizard, setWizard] = useState(false);
  const [projects, setProjects] = useState<Project[]>([]);
  const [loading, setLoading] = useState(true);
  const [saving, setSaving] = useState(false);
  const [error, setError] = useState('');
  const [name, setName] = useState('Northstar Labs EU');
  const [hostname, setHostname] = useState('');

  const loadProjects = async () => {
    try {
      setError('');
      const data = await getProjects();
      setProjects(data);
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Failed to load projects');
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    void loadProjects();
  }, []);

  const handleCreate = async () => {
    if (!name.trim() || !hostname.trim()) {
      setError('Project name and domain are required.');
      return;
    }

    try {
      setSaving(true);
      setError('');

      await createProject({
        name: name.trim(),
        hostname: hostname.trim(),
      });

      setName('');
      setHostname('');
      setWizard(false);
      await loadProjects();
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Failed to create project');
    } finally {
      setSaving(false);
    }
  };

  return (
    <>
      <PageHeader
        eyebrow="01 · Organization"
        title="SEO projects"
        description="Manage domains, ownership, crawl policies, and project-level settings."
        actions={
          <Button variant="primary" onClick={() => setWizard(true)}>
            <Plus size={14} /> Add project
          </Button>
        }
      />

      {error && (
        <p className="mb-4 rounded-lg bg-red-50 p-3 text-sm text-red-600">
          {error}
        </p>
      )}

      {loading ? (
        <p className="p-5 text-sm text-slate-500">Loading projects...</p>
      ) : projects.length === 0 ? (
        <Card className="p-6 text-center">
          <p className="text-sm text-slate-500">No projects found. Add your first project.</p>
        </Card>
      ) : (
        <div className="grid gap-4 md:grid-cols-2 xl:grid-cols-3">
          {projects.map((project) => (
            <Card key={project.id} className="p-5 transition hover:-translate-y-0.5 hover:shadow-lg">
              <div className="flex items-start justify-between">
                <span className="grid h-10 w-10 place-items-center rounded-xl border border-slate-200 bg-slate-50">
                  <Globe2 size={18} className="text-brand" />
                </span>
                <StatusBadge status="fresh" />
              </div>
              <h2 className="mt-4 text-base font-bold text-slate-900">{project.name}</h2>
              <p className="mt-1 font-mono text-xs text-slate-500">{project.hostname}</p>
              <div className="mt-5 grid grid-cols-3 border-t border-slate-100 pt-4 text-center">
                <div><p className="tabular text-lg font-bold">—</p><p className="text-[10px] text-slate-400">Pages</p></div>
                <div><p className="tabular text-lg font-bold">—</p><p className="text-[10px] text-slate-400">Keywords</p></div>
                <div><p className="tabular text-lg font-bold">—</p><p className="text-[10px] text-slate-400">Health</p></div>
              </div>
            </Card>
          ))}
        </div>
      )}

      {wizard && (
        <div className="fixed inset-0 z-50 flex justify-end bg-slate-950/20 backdrop-blur-[2px]">
          <aside className="h-full w-full max-w-md overflow-y-auto border-l border-slate-200 bg-white p-6 shadow-2xl">
            <div className="flex items-center justify-between">
              <div>
                <p className="text-xs text-slate-400">Project onboarding</p>
                <h2 className="mt-1 text-lg font-bold">Add SEO project</h2>
              </div>
              <Button variant="ghost" onClick={() => setWizard(false)}>Close</Button>
            </div>

            <div className="mt-6 space-y-5">
              <label className="block">
                <span className="mb-1.5 block text-xs font-semibold">Project name</span>
                <Input
                  className="w-full"
                  value={name}
                  onChange={(e) => setName(e.target.value)}
                />
              </label>

              <label className="block">
                <span className="mb-1.5 block text-xs font-semibold">Canonical domain</span>
                <Input
                  className="w-full font-mono"
                  placeholder="https://example.com"
                  value={hostname}
                  onChange={(e) => setHostname(e.target.value)}
                />
              </label>

              <div className="grid grid-cols-2 gap-3">
                <label>
                  <span className="mb-1.5 block text-xs font-semibold">Timezone</span>
                  <Select className="w-full">
                    <option>UTC</option>
                    <option>America/New_York</option>
                  </Select>
                </label>
                <label>
                  <span className="mb-1.5 block text-xs font-semibold">Locale</span>
                  <Select className="w-full">
                    <option>en-US</option>
                    <option>en-GB</option>
                  </Select>
                </label>
              </div>

              <Card className="p-4">
                <div className="flex gap-3">
                  <ShieldCheck size={17} className="mt-0.5 text-emerald-500" />
                  <div>
                    <p className="text-sm font-semibold">Domain ownership</p>
                    <p className="mt-1 text-xs leading-5 text-slate-500">
                      Use Search Console or DNS verification before project activation.
                    </p>
                  </div>
                </div>
              </Card>

              <Button
                variant="primary"
                className="w-full"
                onClick={handleCreate}
                disabled={saving}
              >
                {saving ? 'Creating...' : 'Create project'}
              </Button>
            </div>
          </aside>
        </div>
      )}
    </>
  );
}
