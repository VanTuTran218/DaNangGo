'use client';

import { useAsyncData } from '@/hooks/useAsyncData';
import { getAdminDashboardStats, getAdminUserDailyStats, getAdminTodos } from '@/lib/api/admin';
import ColumnChart from '@/components/ui/ColumnChart';
import SkeletonTable from '@/components/ui/SkeletonTable';
import { Users, Building2, Clock, Store, Star, ClipboardList, AlertCircle, ArrowRight } from 'lucide-react';
import Link from 'next/link';

export default function AdminDashboardPage() {
  const { data: stats, loading: loadingStats, error: errorStats, reload: reloadStats } = useAsyncData(getAdminDashboardStats);
  const { data: userChart, loading: loadingChart, error: errorChart, reload: reloadChart } = useAsyncData(getAdminUserDailyStats);
  const { data: todos, loading: loadingTodos } = useAsyncData(getAdminTodos);

  if (errorStats) {
    return (
      <div className="p-6 bg-red-50 rounded-2xl border border-red-200 text-red-700">
        <p className="font-semibold mb-2" role="alert">{errorStats}</p>
        <button
          onClick={reloadStats}
          className="px-4 py-2 bg-red-600 text-white rounded-xl font-semibold text-xs hover:bg-red-700"
        >
          Thử lại
        </button>
      </div>
    );
  }

  const statCards = [
    { title: 'Tổng người dùng', value: stats?.totalUsers ?? 0, icon: Users, color: 'text-blue-600 bg-blue-50', href: '/admin/nguoi-dung' },
    { title: 'Tổng đối tác', value: stats?.totalPartners ?? 0, icon: Building2, color: 'text-teal-600 bg-teal-50', href: '/admin/doi-tac' },
    { title: 'Đối tác chờ duyệt', value: stats?.pendingPartners ?? 0, icon: Clock, color: 'text-amber-600 bg-amber-50', href: '/admin/doi-tac' },
    { title: 'Cơ sở quán chờ duyệt', value: stats?.pendingPlaces ?? 0, icon: Store, color: 'text-orange-600 bg-orange-50', href: '/admin/dia-diem?status=PENDING' },
    { title: 'Tổng địa điểm & cơ sở', value: stats?.totalPlaces ?? 0, icon: Store, color: 'text-emerald-600 bg-emerald-50', href: '/admin/dia-diem' },
    { title: 'Tổng đánh giá', value: stats?.totalReviews ?? 0, icon: Star, color: 'text-purple-600 bg-purple-50', href: '/admin/danh-gia' },
  ];

  return (
    <div className="space-y-8">
      <div>
        <h1 className="text-2xl font-bold text-gray-900">Tổng quan Quản trị</h1>
        <p className="text-sm text-gray-500">Thống kê hoạt động toàn hệ thống DaNangGo.</p>
      </div>

      {/* Stat Cards */}
      {loadingStats ? (
        <SkeletonTable rows={2} cols={3} />
      ) : (
        <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-4">
          {statCards.map((card, idx) => {
            const Icon = card.icon;
            const content = (
              <div className="bg-white rounded-2xl p-5 border border-gray-100 shadow-xs flex items-center justify-between hover:border-teal-300 transition-all group">
                <div>
                  <p className="text-xs font-semibold text-gray-500 group-hover:text-teal-700 transition-colors">{card.title}</p>
                  <p className="text-2xl font-extrabold text-gray-900 mt-1">{card.value}</p>
                </div>
                <div className={`p-3.5 rounded-2xl ${card.color} group-hover:scale-105 transition-transform`}>
                  <Icon className="w-6 h-6" />
                </div>
              </div>
            );
            return card.href ? (
              <Link key={idx} href={card.href}>
                {content}
              </Link>
            ) : (
              <div key={idx}>{content}</div>
            );
          })}
        </div>
      )}

      {/* Chart & Todos */}
      <div className="grid grid-cols-1 lg:grid-cols-3 gap-8">
        <div className="lg:col-span-2">
          {loadingChart ? (
            <SkeletonTable rows={4} cols={1} />
          ) : errorChart ? (
            <div className="p-6 bg-red-50 rounded-2xl border border-red-200 text-red-700">
              <p className="font-semibold mb-2 text-sm" role="alert">{errorChart}</p>
              <button
                onClick={reloadChart}
                className="px-4 py-2 bg-red-600 text-white rounded-xl font-semibold text-xs hover:bg-red-700"
              >
                Thử lại
              </button>
            </div>
          ) : (
            <ColumnChart
              data={userChart || []}
              title="Người dùng mới trong 7 ngày qua"
              subtitle="Số lượt đăng ký tài khoản mới theo ngày"
              barColor="#0d9488"
            />
          )}
        </div>

        {/* Todos Widget */}
        <div className="bg-white rounded-2xl border border-gray-100 p-6 shadow-xs flex flex-col">
          <div className="flex items-center gap-2 mb-4">
            <AlertCircle className="w-5 h-5 text-amber-500" />
            <h3 className="text-base font-bold text-gray-900">Việc cần xử lý ({todos?.length || 0})</h3>
          </div>

          {loadingTodos ? (
            <div className="animate-pulse space-y-3">
              <div className="h-12 bg-gray-100 rounded-xl" />
              <div className="h-12 bg-gray-100 rounded-xl" />
            </div>
          ) : !todos || todos.length === 0 ? (
            <p className="text-xs text-gray-500 py-6 text-center">Không có việc tồn đọng!</p>
          ) : (
            <div className="space-y-3 flex-1">
              {todos.map((todo) => (
                <div key={todo.id} className="p-3 bg-amber-50/60 rounded-xl border border-amber-100 text-xs text-gray-700 space-y-1">
                  <p className="font-bold text-gray-900">{todo.title}</p>
                  <p className="text-gray-600">{todo.description}</p>
                  <div className="pt-1 flex justify-end">
                    <Link
                      href={
                        todo.type === 'PENDING_PARTNER'
                          ? '/admin/doi-tac'
                          : todo.type === 'REPORTED_REVIEW'
                          ? '/admin/danh-gia'
                          : '/admin/dia-diem?status=PENDING'
                      }
                      className="inline-flex items-center gap-1 font-bold text-teal-700 hover:underline"
                    >
                      Xử lý ngay <ArrowRight className="w-3 h-3" />
                    </Link>
                  </div>
                </div>
              ))}
            </div>
          )}
        </div>
      </div>
    </div>
  );
}
