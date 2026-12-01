'use client';

import { Suspense } from 'react';
import { useSearchParams } from 'next/navigation';
import { useAsyncData } from '@/hooks/useAsyncData';
import { getPartnerProfile } from '@/lib/api/partner';
import PlaceForm from '@/components/partner/PlaceForm';
import AccommodationForm from '@/components/partner/AccommodationForm';
import PartnerPageHeader from '@/components/partner/PartnerPageHeader';
import CtaBanner from '@/components/partner/CtaBanner';
import ScrollToTop from '@/components/partner/ScrollToTop';
import { getCurrentSubscription } from '@/lib/api/subscription';
import { Lock, ArrowLeft, AlertCircle, ArrowRight } from 'lucide-react';
import Link from 'next/link';

export default function CreatePartnerPlacePage() {
  return (
    <Suspense fallback={<div className="p-12 text-center text-slate-500">Đang tải...</div>}>
      <CreatePlaceContent />
    </Suspense>
  );
}

function CreatePlaceContent() {
  const searchParams = useSearchParams();
  const { data: profile, loading } = useAsyncData(getPartnerProfile);
  const { data: subData, loading: subLoading } = useAsyncData(getCurrentSubscription);

  const typeParam = searchParams.get('type');
  const placeType: 'amthuc' | 'luutru' =
    typeParam === 'luutru'
      ? 'luutru'
      : typeParam === 'amthuc'
      ? 'amthuc'
      : profile?.serviceType === 'STAY'
      ? 'luutru'
      : 'amthuc';

  if (loading || subLoading) {
    return (
      <div className="p-12 text-center text-slate-500 font-semibold">
        <div className="w-8 h-8 border-3 border-teal-600 border-t-transparent rounded-full animate-spin mx-auto mb-3" />
        Đang kiểm tra quyền đối tác...
      </div>
    );
  }

  // Chặn tạo cơ sở nếu hồ sơ chưa được duyệt
  const isLocked = profile?.status === 'PENDING' || profile?.status === 'REJECTED';
  if (isLocked) {
    return (
      <div className="p-8 md:p-12 bg-white rounded-3xl border border-amber-200 text-center max-w-lg mx-auto shadow-xs space-y-4 my-8">
        <div className="w-14 h-14 bg-amber-100 text-amber-600 rounded-2xl flex items-center justify-center mx-auto">
          <Lock className="w-7 h-7" />
        </div>
        <div>
          <h2 className="text-lg font-bold text-slate-900">Tính năng thêm cơ sở đang bị khóa</h2>
          <p className="text-xs text-slate-600 mt-2 leading-relaxed">
            Hồ sơ đối tác của bạn đang ở trạng thái{' '}
            <span className="font-bold text-amber-700">
              {profile?.status === 'PENDING' ? 'Chờ phê duyệt' : 'Chưa được phê duyệt'}
            </span>
            . Bạn cần được Quản trị viên duyệt hồ sơ trước khi có thể đăng ký và tạo cơ sở dịch vụ mới.
          </p>
        </div>
        <div className="pt-2">
          <Link
            href="/partner/co-so"
            className="inline-flex items-center gap-2 px-4 py-2.5 bg-teal-600 hover:bg-teal-700 text-white rounded-xl text-xs font-bold transition-all shadow-md shadow-teal-600/20 active:scale-95"
          >
            <ArrowLeft className="w-4 h-4" /> Quay lại danh sách cơ sở
          </Link>
        </div>
      </div>
    );
  }

  return (
    <div className="space-y-8">
      <PartnerPageHeader
        breadcrumbs={[
          { label: 'Partner', href: '/partner' },
          { label: 'Cơ sở của tôi', href: '/partner/co-so' },
          { label: placeType === 'luutru' ? 'Thêm nơi lưu trú mới' : 'Thêm cơ sở ẩm thực mới' },
        ]}
        title={placeType === 'luutru' ? 'Thêm cơ sở Lưu trú mới' : 'Thêm cơ sở Ẩm thực mới'}
        description={
          placeType === 'luutru'
            ? 'Điền đầy đủ các thông tin chi tiết của khách sạn, homestay, resort để gửi Ban quản trị tiếp nhận và phê duyệt hiển thị.'
            : 'Điền đầy đủ các thông tin chi tiết của quán ăn, nhà hàng để gửi Ban quản trị tiếp nhận và phê duyệt hiển thị.'
        }
        action={{
          label: 'Quay lại danh sách',
          href: '/partner/co-so',
          variant: 'secondary',
          icon: <ArrowLeft className="w-4 h-4" />,
        }}
      />

      {!subData?.hasActiveSubscription ? (
        <div role="alert" className="p-8 md:p-12 bg-white rounded-3xl border border-amber-200 text-center max-w-lg mx-auto shadow-xs space-y-4 my-4">
          <div className="w-14 h-14 bg-amber-100 text-amber-600 rounded-2xl flex items-center justify-center mx-auto">
            <AlertCircle className="w-7 h-7" />
          </div>
          <div>
            <h2 className="text-lg font-bold text-slate-900">Yêu cầu gói hoạt động còn hiệu lực</h2>
            <p className="text-xs text-slate-600 mt-2 leading-relaxed">
              Bạn cần đăng ký và kích hoạt gói dịch vụ đối tác trước khi có thể tạo và gửi duyệt cơ sở mới trên hệ thống DaNangGo.
            </p>
          </div>
          <div className="pt-2 flex flex-wrap items-center justify-center gap-3">
            <Link
              href="/partner/goi-dich-vu"
              className="inline-flex items-center gap-2 px-4 py-2.5 bg-amber-600 hover:bg-amber-700 text-white rounded-xl text-xs font-bold transition-all shadow-md shadow-amber-600/20 active:scale-95"
            >
              Đăng ký gói hoạt động <ArrowRight className="w-4 h-4" />
            </Link>
            <Link
              href="/partner/co-so"
              className="inline-flex items-center gap-2 px-4 py-2.5 bg-slate-100 hover:bg-slate-200 text-slate-700 rounded-xl text-xs font-bold transition-all active:scale-95"
            >
              <ArrowLeft className="w-4 h-4" /> Quay lại danh sách
            </Link>
          </div>
        </div>
      ) : placeType === 'luutru' ? (
        <AccommodationForm />
      ) : (
        <PlaceForm />
      )}

      <CtaBanner />
      <ScrollToTop />
    </div>
  );
}
