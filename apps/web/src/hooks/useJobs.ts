import { useEffect, useState } from 'react';
import type { Job } from '@/types';

export function useJobs(initial: Job[] = []) {
  const [jobs, setJobs] = useState<Job[]>(initial);

  useEffect(() => {
    if (!jobs.some((job) => job.status === 'running' || job.status === 'queued')) return;
    const timer = window.setInterval(() => {
      setJobs((current) =>
        current.map((job) => {
          if (job.status !== 'running') return job;
          const progress = Math.min(100, (job.progress ?? 0) + 8);
          return progress >= 100 ? { ...job, progress, status: 'completed' } : { ...job, progress };
        }),
      );
    }, 1400);
    return () => window.clearInterval(timer);
  }, [jobs]);

  return { jobs, setJobs };
}
