import { useState } from 'react';
import { Navigate, Route, Routes } from 'react-router-dom';
import { AppShell } from '@/components/AppShell';
import { useJobs } from '@/hooks/useJobs';
import AuthPage from '@/pages/AuthPage';
import DashboardPage from '@/pages/DashboardPage';
import ProjectsPage from '@/pages/ProjectsPage';
import CrawlerPage from '@/pages/CrawlerPage';
import KeywordsPage from '@/pages/KeywordsPage';
import ClustersPage from '@/pages/ClustersPage';
import SerpPage from '@/pages/SerpPage';
import AuditsPage from '@/pages/AuditsPage';
import OnpagePage from '@/pages/OnpagePage';
import ContentPage from '@/pages/ContentPage';
import AnalyticsPage from '@/pages/AnalyticsPage';
import RecommendationsPage from '@/pages/RecommendationsPage';
import { BacklinksPage, InternalLinksPage, ReportsPage, TasksPage } from '@/pages/GenericPages';

export default function App() {
  const [authenticated, setAuthenticated] = useState(() => Boolean(localStorage.getItem('seo_access_token')));
  const { jobs } = useJobs([
    { id: 'job-crawl-1', status: 'running', label: 'Crawler run', progress: 68 },
  ]);

  if (!authenticated) return <AuthPage onLogin={() => setAuthenticated(true)} />;

  return (
    <AppShell jobs={jobs}>
      <Routes>
        <Route path="/" element={<DashboardPage />} />
        <Route path="/projects" element={<ProjectsPage />} />
        <Route path="/crawler" element={<CrawlerPage />} />
        <Route path="/keywords" element={<KeywordsPage />} />
        <Route path="/clusters" element={<ClustersPage />} />
        <Route path="/serp" element={<SerpPage />} />
        <Route path="/audits" element={<AuditsPage />} />
        <Route path="/onpage" element={<OnpagePage />} />
        <Route path="/content" element={<ContentPage />} />
        <Route path="/briefs" element={<Navigate to="/content" replace />} />
        <Route path="/internal-links" element={<InternalLinksPage />} />
        <Route path="/backlinks" element={<BacklinksPage />} />
        <Route path="/analytics" element={<AnalyticsPage />} />
        <Route path="/recommendations" element={<RecommendationsPage />} />
        <Route path="/tasks" element={<TasksPage />} />
        <Route path="/reports" element={<ReportsPage />} />
        <Route path="*" element={<Navigate to="/" replace />} />
      </Routes>
    </AppShell>
  );
}
