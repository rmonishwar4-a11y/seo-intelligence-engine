import { useCallback, useMemo, useState } from 'react';
import type { Role, User } from '@/types';

const fixtureUser: User = {
  id: 'user-1',
  name: 'Alex Morgan',
  email: 'alex@searchlight.ai',
  role: 'seo_manager',
};

export function useAuth() {
  const [user, setUser] = useState<User>(() => {
    const stored = localStorage.getItem('seo_user');
    return stored ? JSON.parse(stored) : fixtureUser;
  });

  const can = useCallback(
    (roles: Role[]) => roles.includes(user.role),
    [user.role],
  );

  const signOut = useCallback(() => {
    localStorage.removeItem('seo_access_token');
    localStorage.removeItem('seo_refresh_token');
    localStorage.removeItem('seo_user');
  }, []);

  return useMemo(() => ({ user, setUser, can, signOut }), [user, setUser, can, signOut]);
}
