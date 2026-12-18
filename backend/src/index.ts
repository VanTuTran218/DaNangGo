import { storedImagesRouter } from './modules/uploads/images.routes';
import { ensureUploadedImagesSchema } from './modules/uploads/images.repository';
import express from 'express';
import cors from 'cors';
import cookieParser from 'cookie-parser';
import dotenv from 'dotenv';
import helmet from 'helmet';
import { connectDB, closeDB } from './config/db';
import itinerariesRouter from './modules/itineraries/itineraries.routes';
import authRouter, { adminRouter } from './modules/auth/auth.routes';
import placesRouter from './modules/places/places.routes';
import adminPartnersRouter from './modules/admin/partners.routes';
import { adminPlacesRouter } from './modules/admin/admin.routes';
import { adminReviewsRouter, userReviewsRouter } from './modules/reviews/reviews.routes';
import { ensureReviewsSchema, syncAllPlaceReviewSummaries } from './modules/reviews/reviews.repository';
import accommodationsRouter from './modules/accommodations/accommodations.routes';
import travelRouter from './modules/routes/travel.routes';
import adminContentRouter from './modules/admin/admin-content.routes';
import restaurantRouter from './modules/restaurants/restaurants.routes';
import categoriesRouter from './modules/categories/categories.routes';
import menuItemsRouter from './modules/menu-items/menu-items.routes';
import attractionsRouter from './modules/attractions/attractions.routes';
import partnerRouter from './modules/partner/partner.routes';
import bookingsRouter from './modules/bookings/bookings.routes';
import { syncDemoPartnerProfileConsistency } from './modules/partner/partner.repository';
import { polishDemoData } from './modules/admin/demo-data-polish';
import subscriptionsRouter from './modules/subscriptions/subscriptions.routes';
import adminSubscriptionsRouter from './modules/admin/subscriptions.routes';
import adminUsersRouter from './modules/admin/users.routes';
import { deleteUserByEmailIfExists } from './modules/admin/users.repository';
import favoritesRouter from './modules/favorites/favorites.routes';
import sepayWebhookRouter from './modules/subscriptions/sepay.routes';
import recommendationsRouter from './modules/recommendations/recommendations.routes';
import weatherRouter from './modules/weather/weather.routes';
import { warmUpWeatherCache } from './modules/weather/weather.service';
import chatRouter from './modules/chat/chat.routes';
import { surveysRouter,adminSurveysRouter } from './modules/surveys/surveys.routes';
import { dispatchCompletedTripSurveyInvites } from './modules/surveys/surveys.mailer';
import {
  publicEventsRouter,
  adminEventsRouter,
  adminEventSubmissionsRouter,
} from './modules/events/events.routes';
import { ensureEventsSchemaAndSeed } from './modules/events/events.repository';
import { aiRouter } from './modules/ai/ai.routes';
import uploadsRouter from './modules/uploads/media-upload.routes';
import { csrfProtection } from './middleware/csrf.middleware';
import { errorHandler } from './middleware/error-handler';

// Load biến môi trường từ .env
dotenv.config();

const app = express();
app.set('trust proxy', 1);
const PORT = process.env.PORT || 5000;

// ==================== MIDDLEWARE ====================
const frontendOrigin = new URL(process.env.FRONTEND_URL || 'http://localhost:3000').origin;
const allowedOrigins = [frontendOrigin];
if (process.env.NODE_ENV !== 'production') {
  if (frontendOrigin === 'http://localhost:3000') allowedOrigins.push('http://localhost:3001');
  if (frontendOrigin === 'http://localhost:3001') allowedOrigins.push('http://localhost:3000');
}
app.use(
  helmet({
    crossOriginResourcePolicy: { policy: 'cross-origin' },
  })
);
app.use(cors({ origin: allowedOrigins, credentials: true }));
app.use(cookieParser());
app.use('/uploads', storedImagesRouter);
// SePay HMAC must be verified against the original request bytes before JSON parsing.
app.use('/api/webhooks/sepay', sepayWebhookRouter);
app.use(express.json());
app.use(express.urlencoded({ extended: true }));
app.use(csrfProtection(allowedOrigins));

// ==================== ROUTES ====================
app.use('/api/itineraries', itinerariesRouter);
app.use('/api/auth', authRouter);
app.use('/api/admin/auth', adminRouter);
app.use('/api/admin/partners', adminPartnersRouter);
app.use('/api/admin/users', adminUsersRouter);
app.use('/api/favorites', favoritesRouter);
app.use('/api/admin/places', adminPlacesRouter);
app.use('/api/admin/subscriptions', adminSubscriptionsRouter);
app.use('/api/subscriptions', subscriptionsRouter);
app.use('/api/chat', chatRouter);
app.use('/api/ai', aiRouter);
app.use('/api/surveys', surveysRouter);
app.use('/api/admin/surveys', adminSurveysRouter);
app.use('/api/events', publicEventsRouter);
app.use('/api/admin/events', adminEventsRouter);
app.use('/api/admin/event-submissions', adminEventSubmissionsRouter);
app.use('/api/recommendations', recommendationsRouter);
app.use('/api/weather', weatherRouter);
app.use('/api/places', placesRouter);
app.use('/api/admin/reviews', adminReviewsRouter);
app.use('/api/reviews', userReviewsRouter);
app.use('/api/accommodations', accommodationsRouter);
app.use('/api/routes', travelRouter);
app.use('/api/admin', adminContentRouter);
app.use('/api/restaurants', restaurantRouter);
app.use('/api/menu-items', menuItemsRouter);
app.use('/api/attractions', attractionsRouter);
app.use('/api/partner', partnerRouter);
app.use('/api/bookings', bookingsRouter);
app.use('/api/uploads', uploadsRouter);
app.use('/api', categoriesRouter);
app.use('/api/categories', categoriesRouter);

// TODO: Import và đăng ký các router theo từng module
// import authRouter from './modules/auth/auth.routes';
// import usersRouter from './modules/users/users.routes';
// import placesRouter from './modules/places/places.routes';

// Kiểm tra server đang chạy
app.get('/api/health', (req, res) => {
  res.json({ status: 'ok', message: 'DaNangGo API đang chạy 🚀' });
});

app.use(errorHandler);

// ==================== KHỞI ĐỘNG SERVER ====================
async function startServer() {
  try {
    // Kết nối database trước khi lắng nghe request
    await connectDB();
    await ensureUploadedImagesSchema();
    await ensureReviewsSchema().catch((err) => {
      console.warn('[Reviews] Khởi tạo schema đánh giá cảnh báo:', (err as Error)?.message);
    });
    await syncAllPlaceReviewSummaries()
      .then((synced) => {
        if (synced > 0) {
          console.log(`⭐ Đã đồng bộ avg_rating & review_count từ đánh giá thực tế cho ${synced} địa điểm.`);
        }
      })
      .catch((err) => {
        console.warn('[Reviews] Đồng bộ điểm đánh giá cảnh báo:', (err as Error)?.message);
      });
    await ensureEventsSchemaAndSeed().catch((err) => {
      console.warn('[Events] Khởi tạo schema sự kiện cảnh báo:', (err as Error)?.message);
    });
    await syncDemoPartnerProfileConsistency()
      .then((updated) => {
        if (updated > 0) {
          console.log('🏪 Đã đồng bộ hồ sơ đối tác mẫu khớp với cơ sở Mì Hoành Thánh Tàu Bay.');
        }
      })
      .catch((err) => {
        console.warn('[Partner] Đồng bộ hồ sơ đối tác mẫu cảnh báo:', (err as Error)?.message);
      });
    await polishDemoData()
      .then(() => {
        console.log('✨ Đã làm sạch và đồng bộ dữ liệu demo cho Admin & Partner Dashboard.');
      })
      .catch((err) => {
        console.warn('[DemoData] Làm sạch dữ liệu demo cảnh báo:', (err as Error)?.message);
      });
    await deleteUserByEmailIfExists('tuan++++@gmail.com')
      .then((deleted) => {
        if (deleted) {
          console.log('🧹 Đã xóa tài khoản tuan++++@gmail.com khỏi database.');
        }
      })
      .catch((err) => {
        console.warn('[Users] Dọn dẹp tài khoản tuan++++@gmail.com cảnh báo:', (err as Error)?.message);
      });

    // Khởi tạo bảng cache thời tiết và làm ấm bản tin Đà Nẵng định kỳ để không bao giờ gặp lỗi 429 khi demo/truy cập
    void warmUpWeatherCache().catch(() => {});
    const weatherRefreshTimer = setInterval(() => {
      void warmUpWeatherCache().catch(() => {});
    }, 15 * 60 * 1000);
    weatherRefreshTimer.unref();

    const server = app.listen(PORT, () => {
      console.log(`🚀 Server đang chạy tại http://localhost:${PORT}`);
      console.log(`📡 Health check: http://localhost:${PORT}/api/health`);
    });

    // Luồng B: Định kỳ tự động quét các lịch trình đã kết thúc tại Đà Nẵng để gửi email mời khảo sát
    const tripInviteTimer = setInterval(() => {
      dispatchCompletedTripSurveyInvites(10).catch((err) => {
        console.warn('[TripSurveyInvite] Bỏ qua lượt quét định kỳ:', (err as Error)?.message);
      });
    }, 30 * 60 * 1000);
    tripInviteTimer.unref();
    setTimeout(() => {
      dispatchCompletedTripSurveyInvites(10).catch(() => {});
    }, 15_000).unref();

    // Graceful shutdown - đóng DB khi tắt server
    process.on('SIGTERM', async () => {
      console.log('Đang tắt server...');
      await closeDB();
      server.close(() => process.exit(0));
    });

    process.on('SIGINT', async () => {
      console.log('\nĐang tắt server...');
      await closeDB();
      server.close(() => process.exit(0));
    });

  } catch (error) {
    console.error('❌ Không thể khởi động server:', error);
    process.exit(1);
  }
}

startServer();

export default app;
