
import { useState } from 'react';
import { LockKeyhole } from 'lucide-react';
import { Card, Button, Input } from '@/components/ui';

export default function AuthPage({ onLogin }: { onLogin: () => void }) {
  const [loading, setLoading] = useState(false);
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [error, setError] = useState('');

  async function handleLogin(event: React.FormEvent<HTMLFormElement>) {
    event.preventDefault();

    setLoading(true);
    setError('');

    try {
      const response = await fetch('/api/v1/auth/login', {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
        },
        body: JSON.stringify({ email, password }),
      });

      const data = await response.json();

      if (!response.ok) {
        throw new Error(
          data.message ||
          data.error?.message ||
          'Invalid email or password',
        );
      }

      if (!data.accessToken || !data.refreshToken) {
        throw new Error('Login tokens were not received from the server.');
      }

      localStorage.setItem('seo_access_token', data.accessToken);
      localStorage.setItem('seo_refresh_token', data.refreshToken);

      onLogin();
    } catch (err) {
      setError(
        err instanceof Error
          ? err.message
          : 'Unable to connect to the server.',
      );
    } finally {
      setLoading(false);
    }
  }

  return (
    <div className="grid min-h-screen place-items-center bg-canvas p-4">
      <Card className="w-full max-w-sm p-6">
        <div className="grid h-10 w-10 place-items-center rounded-xl bg-brand text-sm font-bold text-white">
          S
        </div>

        <h1 className="mt-5 text-xl font-bold tracking-tight">
          Sign in to Searchlight
        </h1>

        <p className="mt-1 text-xs text-slate-400">
          SEO intelligence workspace
        </p>

        <form className="mt-6 space-y-4" onSubmit={handleLogin}>
          <label className="block">
            <span className="mb-1.5 block text-xs font-semibold">
              Email
            </span>
            <Input
              className="w-full"
              type="email"
              value={email}
              onChange={(event) => setEmail(event.target.value)}
              placeholder="Enter your email"
              required
            />
          </label>

          <label className="block">
            <span className="mb-1.5 block text-xs font-semibold">
              Password
            </span>
            <Input
              className="w-full"
              type="password"
              value={password}
              onChange={(event) => setPassword(event.target.value)}
              placeholder="Enter your password"
              required
            />
          </label>

          {error && (
            <p className="text-sm text-red-500" role="alert">
              {error}
            </p>
          )}

          <Button
            type="submit"
            variant="primary"
            className="w-full"
            disabled={loading}
          >
            <LockKeyhole size={14} />
            {loading ? 'Signing in...' : 'Sign in'}
          </Button>
        </form>
      </Card>
    </div>
  );
}
