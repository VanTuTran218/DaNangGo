'use client';

import { Suspense } from 'react';
import { useAuth } from '@/contexts/AuthContext';
import { VipLanding } from '@/components/vip/VipLanding';
import { VipDashboard } from '@/components/vip/VipDashboard';

function VipLoader() {
  return (
    <div className="min-h-screen bg-[#06151C] flex flex-col items-center justify-center gap-4">
      <div className="h-11 w-11 rounded-full border-2 border-[#E6D9B7]/25 border-t-[#E6D9B7] animate-spin" />
      <span className="text-xs uppercase tracking-[0.22em] text-[#E6D9B7]/75">
        DanangGo VIP
      </span>
    </div>
  );
}

export default function VipPage() {
  const { user, updateUser, loading } = useAuth();

  if (loading) {
    return <VipLoader />;
  }

  if (!user || !user.membership?.isVip) {
    return (
      <Suspense fallback={<VipLoader />}>
        <VipLanding user={user} updateUser={updateUser} />
      </Suspense>
    );
  }

  return <VipDashboard user={user} />;
}
