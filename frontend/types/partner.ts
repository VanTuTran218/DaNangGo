export type ServiceType = 'STAY' | 'TABLE' | 'TICKET';
export type PartnerPlaceCategory = 'luutru' | 'amthuc' | 'diemdulich';
export type PartnerPlaceStatus = 'PENDING' | 'APPROVED' | 'REJECTED' | 'HIDDEN' | 'ACTIVE' | 'LOCKED';
export type BookingStatus = 'PENDING' | 'CONFIRMED' | 'COMPLETED' | 'CANCELLED';
export type PaymentMethod = 'CASH' | 'TRANSFER';
export type PartnerAccountStatus = 'PENDING' | 'APPROVED' | 'REJECTED' | 'LOCKED';

export interface PartnerDashboardStats {
  totalPlaces: number;
  totalViews: number;
  totalBookings: number;
  avgRating: number;
}

export interface PartnerOpeningHour {
  dayOfWeek: number; // 1 (Chủ Nhật) .. 7 (Thứ Bảy)
  openTime: string;  // 'HH:mm'
  closeTime: string; // 'HH:mm'
}

export interface PartnerPlace {
  id: string;
  placeId?: number;
  name: string;
  category: PartnerPlaceCategory;
  description: string;
  address: string;
  area: string;
  districtId?: number;
  cuisineId?: number;
  cuisineName?: string;
  priceMin: number;
  priceMax?: number;
  priceUnit?: string;
  openHours: string;
  openDays: string[];
  openingHours?: PartnerOpeningHour[];
  amenities: string[];
  images: string[];
  lat: number;
  lng: number;
  status: PartnerPlaceStatus;
  viewCount?: number;
  bookingUrl?: string;
  phone?: string;
  website?: string;
  partnerId?: number;
  rejectReason?: string;
  placeType?: 'RESTAURANT' | 'ACCOMMODATION' | 'ATTRACTION';
  accommodationType?: 'HOTEL' | 'HOMESTAY' | 'RESORT' | 'HOSTEL' | 'APARTMENT';
  starRating?: number;
  checkInTime?: string;
  checkOutTime?: string;
  roomCount?: number;
  amenityIds?: number[];
  createdAt: string;
}

export interface PartnerBooking {
  id: string;
  bookingCode: string;
  placeId: string;
  placeName: string;
  customerName: string;
  customerPhone: string;
  customerEmail: string;
  date: string;
  numGuests: number;
  totalPrice: number;
  paymentMethod: PaymentMethod;
  status: BookingStatus;
  note?: string;
  unreadMessageCount?: number;
  messageCount?: number;
  createdAt: string;
}

export interface PartnerReviewReply {
  content: string;
  createdAt: string;
}

export interface PartnerReview {
  id: string;
  placeId: string;
  placeName: string;
  customerName: string;
  customerAvatar?: string;
  rating: number;
  comment: string;
  createdAt: string;
  reply?: PartnerReviewReply;
}

export interface PartnerProfile {
  id: string;
  businessName: string;
  serviceType: ServiceType;
  taxCode: string;
  address: string;
  phone: string;
  email: string;
  status: PartnerAccountStatus;
  rejectReason?: string;
  reviewedAt?: string;
}

export interface DailyBookingStat {
  date: string;
  count: number;
}
