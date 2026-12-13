import { Area, AreaChart, CartesianGrid, ResponsiveContainer, Tooltip, XAxis, YAxis } from 'recharts';

export function OrganicChart({ data }: { data: Array<Record<string, string | number>> }) {
  return (
    <div className="h-[270px] w-full">
      <ResponsiveContainer width="100%" height="100%">
        <AreaChart data={data} margin={{ top: 10, right: 4, left: -18, bottom: 0 }}>
          <defs>
            <linearGradient id="organic" x1="0" y1="0" x2="0" y2="1">
              <stop offset="5%" stopColor="#5b5cf0" stopOpacity={0.16} />
              <stop offset="95%" stopColor="#5b5cf0" stopOpacity={0} />
            </linearGradient>
          </defs>
          <CartesianGrid stroke="#eef0f4" vertical={false} />
          <XAxis dataKey="date" axisLine={false} tickLine={false} tick={{ fill: '#94a3b8', fontSize: 11 }} />
          <YAxis axisLine={false} tickLine={false} tick={{ fill: '#94a3b8', fontSize: 11 }} tickFormatter={(value) => `${Math.round(Number(value) / 1000)}k`} />
          <Tooltip
            contentStyle={{ borderRadius: 10, border: '1px solid #e2e8f0', boxShadow: '0 8px 24px rgba(15,23,42,.08)', fontSize: 12 }}
          />
          <Area type="monotone" dataKey="clicks" stroke="#5b5cf0" strokeWidth={2} fill="url(#organic)" />
        </AreaChart>
      </ResponsiveContainer>
    </div>
  );
}
