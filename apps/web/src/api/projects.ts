
import { apiRequest } from './client';
import type { Project } from '@/types';

export const getProjects = () =>
  apiRequest<Project[]>('/projects');

export const createProject = (data: {
  name: string;
  hostname: string;
}) =>
  apiRequest<Project>('/projects', {
    method: 'POST',
    body: JSON.stringify(data),
  });

export const updateProject = (
  id: string,
  data: { name?: string; hostname?: string },
) =>
  apiRequest<Project>(`/projects/${id}`, {
    method: 'PATCH',
    body: JSON.stringify(data),
  });

export const deleteProject = (id: string) =>
  apiRequest<Project>(`/projects/${id}`, {
    method: 'DELETE',
  });
