import bcrypt from 'bcryptjs';
import { getPool, sql } from '../../config/db';

const CLEAN_REVIEWER_NAMES = [
  'Nguyễn Minh Khang',
  'Trần Ngọc Lan',
  'Lê Quốc Bảo',
  'Phạm Thùy Dương',
  'Hoàng Gia Huy',
  'Vũ Thảo Nguyên',
  'Đặng Anh Tuấn',
  'Bùi Khánh Linh',
  'Đỗ Nhật Nam',
  'Ngô Phương Vy',
];

const CLEAN_PARTNER_OWNER_NAMES = [
  'Nguyễn Thanh Tùng',
  'Trần Thị Thu Hà',
  'Lê Văn Hùng',
  'Phạm Hoàng Yến',
  'Võ Đức Mạnh',
  'Đỗ Thị Kim Anh',
  'Huỳnh Tấn Phát',
  'Bùi Thị Mai Phương',
  'Phan Quốc Việt',
  'Trương Thị Hồng Nhung',
  'Lý Minh Quân',
  'Đinh Thị Bảo Trâm',
  'Dương Công Danh',
  'Tô Thị Thanh Thảo',
  'Mai Xuân Trường',
];

const NATURAL_REVIEWS_5 = [
  'Phòng ốc sạch sẽ, rộng rãi, nhân viên lễ tân nhiệt tình và hỗ trợ nhận phòng rất nhanh.',
  'Vị trí thuận tiện đi biển Mỹ Khê, không gian yên tĩnh, bữa sáng đa dạng và ngon miệng.',
  'Dịch vụ chuyên nghiệp, phòng view đẹp và thoáng mát. Gia đình mình rất hài lòng khi lưu trú tại đây.',
  'Trải nghiệm tuyệt vời tại Đà Nẵng! Cơ sở vật chất hiện đại, sạch sẽ và rất đáng tiền.',
  'Nhân viên thân thiện, tư vấn điểm ăn uống quanh khu vực rất chu đáo. Chắc chắn sẽ quay lại.',
];

const NATURAL_REVIEWS_4 = [
  'Phòng đẹp, sạch sẽ và gần trung tâm. Giờ cao điểm cuối tuần hơi đông nhưng nhân viên xử lý khá tốt.',
  'Không gian dễ chịu, giá hợp lý so với chất lượng dịch vụ. Bữa sáng ổn, sẽ giới thiệu cho bạn bè.',
  'Trải nghiệm lưu trú tốt, giường êm và wifi mạnh. Điểm cộng lớn là thái độ phục vụ rất lịch sự.',
];

const DEMO_USERS: Array<{
  email: string;
  publicId: string;
  name: string;
  phone: string;
  daysAgo: number;
  hourUtc: number;
}> = [
  // 6 ngày trước (2)
  { email: 'minhanh.nguyen@gmail.com', publicId: 'KH-DNG-2601', name: 'Nguyễn Minh Anh', phone: '0905102301', daysAgo: 6, hourUtc: 2 },
  { email: 'quochuy.tran@gmail.com', publicId: 'KH-DNG-2602', name: 'Trần Quốc Huy', phone: '0914102302', daysAgo: 6, hourUtc: 8 },
  // 5 ngày trước (3)
  { email: 'thaochi.le@gmail.com', publicId: 'KH-DNG-2603', name: 'Lê Thảo Chi', phone: '0935102303', daysAgo: 5, hourUtc: 3 },
  { email: 'ducthinh.pham@gmail.com', publicId: 'KH-DNG-2604', name: 'Phạm Đức Thịnh', phone: '0988102304', daysAgo: 5, hourUtc: 6 },
  { email: 'haianh.vo@gmail.com', publicId: 'KH-DNG-2605', name: 'Võ Hải Anh', phone: '0905102305', daysAgo: 5, hourUtc: 11 },
  // 4 ngày trước (4)
  { email: 'lanphuong.hoang@gmail.com', publicId: 'KH-DNG-2606', name: 'Hoàng Lan Phương', phone: '0913102306', daysAgo: 4, hourUtc: 2 },
  { email: 'tuananh.vu@gmail.com', publicId: 'KH-DNG-2607', name: 'Vũ Tuấn Anh', phone: '0977102307', daysAgo: 4, hourUtc: 5 },
  { email: 'ngocdiem.dang@gmail.com', publicId: 'KH-DNG-2608', name: 'Đặng Ngọc Diễm', phone: '0935102308', daysAgo: 4, hourUtc: 9 },
  { email: 'quangvinh.bui@gmail.com', publicId: 'KH-DNG-2609', name: 'Bùi Quang Vinh', phone: '0905102309', daysAgo: 4, hourUtc: 13 },
  // 3 ngày trước (3)
  { email: 'khanhngan.do@gmail.com', publicId: 'KH-DNG-2610', name: 'Đỗ Khánh Ngân', phone: '0918102310', daysAgo: 3, hourUtc: 3 },
  { email: 'minhquan.ngo@gmail.com', publicId: 'KH-DNG-2611', name: 'Ngô Minh Quân', phone: '0905102311', daysAgo: 3, hourUtc: 7 },
  { email: 'tramanh.huynh@gmail.com', publicId: 'KH-DNG-2612', name: 'Huỳnh Trâm Anh', phone: '0932102312', daysAgo: 3, hourUtc: 12 },
  // 2 ngày trước (5)
  { email: 'baolong.phan@gmail.com', publicId: 'KH-DNG-2613', name: 'Phan Bảo Long', phone: '0905102313', daysAgo: 2, hourUtc: 1 },
  { email: 'thuytrang.truong@gmail.com', publicId: 'KH-DNG-2614', name: 'Trương Thùy Trang', phone: '0914102314', daysAgo: 2, hourUtc: 4 },
  { email: 'giabao.ly@gmail.com', publicId: 'KH-DNG-2615', name: 'Lý Gia Bảo', phone: '0989102315', daysAgo: 2, hourUtc: 7 },
  { email: 'kimngan.dinh@gmail.com', publicId: 'KH-DNG-2616', name: 'Đinh Kim Ngân', phone: '0935102316', daysAgo: 2, hourUtc: 10 },
  { email: 'hoangnam.duong@gmail.com', publicId: 'KH-DNG-2617', name: 'Dương Hoàng Nam', phone: '0905102317', daysAgo: 2, hourUtc: 14 },
  // 1 ngày trước (6)
  { email: 'myduyen.to@gmail.com', publicId: 'KH-DNG-2618', name: 'Tô Mỹ Duyên', phone: '0915102318', daysAgo: 1, hourUtc: 1 },
  { email: 'anhkhoa.mai@gmail.com', publicId: 'KH-DNG-2619', name: 'Mai Anh Khoa', phone: '0905102319', daysAgo: 1, hourUtc: 3 },
  { email: 'thanhnhan.nguyen@gmail.com', publicId: 'KH-DNG-2620', name: 'Nguyễn Thanh Nhàn', phone: '0935102320', daysAgo: 1, hourUtc: 6 },
  { email: 'vankhanh.tran@gmail.com', publicId: 'KH-DNG-2621', name: 'Trần Văn Khánh', phone: '0976102321', daysAgo: 1, hourUtc: 8 },
  { email: 'yennhi.le@gmail.com', publicId: 'KH-DNG-2622', name: 'Lê Yến Nhi', phone: '0905102322', daysAgo: 1, hourUtc: 11 },
  { email: 'trungtin.pham@gmail.com', publicId: 'KH-DNG-2623', name: 'Phạm Trung Tín', phone: '0919102323', daysAgo: 1, hourUtc: 14 },
  // Hôm nay (5)
  { email: 'phuongthao.vo@gmail.com', publicId: 'KH-DNG-2624', name: 'Võ Phương Thảo', phone: '0905102324', daysAgo: 0, hourUtc: 1 },
  { email: 'huyhoang.hoang@gmail.com', publicId: 'KH-DNG-2625', name: 'Hoàng Huy Hoàng', phone: '0935102325', daysAgo: 0, hourUtc: 2 },
  { email: 'linhchi.vu@gmail.com', publicId: 'KH-DNG-2626', name: 'Vũ Linh Chi', phone: '0914102326', daysAgo: 0, hourUtc: 3 },
  { email: 'nhatminh.dang@gmail.com', publicId: 'KH-DNG-2627', name: 'Đặng Nhật Minh', phone: '0988102327', daysAgo: 0, hourUtc: 4 },
  { email: 'ngocanh.bui@gmail.com', publicId: 'KH-DNG-2628', name: 'Bùi Ngọc Ánh', phone: '0905102328', daysAgo: 0, hourUtc: 5 },
];

const DEMO_SUBSCRIPTIONS: Array<{
  txCode: string;
  businessNameLike: string;
  packageCode: '1_MONTH' | '6_MONTHS' | '1_YEAR';
  price: number;
  durationMonths: number;
  daysAgo: number;
  status: 'PAID' | 'PENDING';
}> = [
  { txCode: 'DNGDEMO2601', businessNameLike: '%Furama%', packageCode: '1_YEAR', price: 4500000, durationMonths: 12, daysAgo: 11, status: 'PAID' },
  { txCode: 'DNGDEMO2602', businessNameLike: '%Naman%', packageCode: '1_YEAR', price: 4500000, durationMonths: 12, daysAgo: 10, status: 'PAID' },
  { txCode: 'DNGDEMO2603', businessNameLike: '%TIA Wellness%', packageCode: '6_MONTHS', price: 2500000, durationMonths: 6, daysAgo: 9, status: 'PAID' },
  { txCode: 'DNGDEMO2604', businessNameLike: '%Rom Casa%', packageCode: '1_MONTH', price: 500000, durationMonths: 1, daysAgo: 8, status: 'PAID' },
  { txCode: 'DNGDEMO2605', businessNameLike: '%Scala Hostel%', packageCode: '1_MONTH', price: 500000, durationMonths: 1, daysAgo: 7, status: 'PAID' },
  { txCode: 'DNGDEMO2606', businessNameLike: '%Backpacker%', packageCode: '6_MONTHS', price: 2500000, durationMonths: 6, daysAgo: 6, status: 'PAID' },
  { txCode: 'DNGDEMO2607', businessNameLike: '%Mộc House%', packageCode: '6_MONTHS', price: 2500000, durationMonths: 6, daysAgo: 5, status: 'PAID' },
  { txCode: 'DNGDEMO2608', businessNameLike: '%Banana Flower%', packageCode: '1_MONTH', price: 500000, durationMonths: 1, daysAgo: 4, status: 'PAID' },
  { txCode: 'DNGDEMO2609', businessNameLike: '%Dolphin%', packageCode: '6_MONTHS', price: 2500000, durationMonths: 6, daysAgo: 3, status: 'PAID' },
  { txCode: 'DNGDEMO2610', businessNameLike: '%Sala Danang%', packageCode: '1_YEAR', price: 4500000, durationMonths: 12, daysAgo: 2, status: 'PAID' },
  { txCode: 'DNGDEMO2611', businessNameLike: '%HAIAN%', packageCode: '1_YEAR', price: 4500000, durationMonths: 12, daysAgo: 1, status: 'PAID' },
  { txCode: 'DNGDEMO2612', businessNameLike: '%Monarque%', packageCode: '6_MONTHS', price: 2500000, durationMonths: 6, daysAgo: 0, status: 'PAID' },
  { txCode: 'DNGDEMO2613', businessNameLike: '%Lantana%', packageCode: '1_MONTH', price: 500000, durationMonths: 1, daysAgo: 0, status: 'PENDING' },
];

const DEMO_PARTNER_BOOKINGS: Array<{
  customerName: string;
  customerPhone: string;
  numGuests: number;
  daysAgo: number;
  visitOffsetDays: number;
  status: 'COMPLETED' | 'CONFIRMED' | 'PENDING';
  note: string;
}> = [
  { customerName: 'Nguyễn Minh Anh', customerPhone: '0905102301', numGuests: 2, daysAgo: 6, visitOffsetDays: -6, status: 'COMPLETED', note: 'Ăn sáng lúc 7h30, 2 tô mì hoành thánh đặc biệt.' },
  { customerName: 'Trần Quốc Huy', customerPhone: '0914102302', numGuests: 4, daysAgo: 5, visitOffsetDays: -5, status: 'COMPLETED', note: 'Gia đình 4 người ăn trưa lúc 11h30.' },
  { customerName: 'Lê Thảo Chi', customerPhone: '0935102303', numGuests: 3, daysAgo: 4, visitOffsetDays: -4, status: 'COMPLETED', note: 'Đến lúc 18h30, ưu tiên bàn mát gần quạt.' },
  { customerName: 'Phạm Đức Thịnh', customerPhone: '0988102304', numGuests: 2, daysAgo: 3, visitOffsetDays: -3, status: 'COMPLETED', note: 'Không hành ngò cho 1 tô.' },
  { customerName: 'Hoàng Lan Phương', customerPhone: '0913102306', numGuests: 5, daysAgo: 2, visitOffsetDays: 0, status: 'CONFIRMED', note: 'Nhóm bạn 5 người ghé lúc 19h tối nay.' },
  { customerName: 'Vũ Tuấn Anh', customerPhone: '0977102307', numGuests: 2, daysAgo: 1, visitOffsetDays: 1, status: 'CONFIRMED', note: 'Đặt bàn sáng mai 8h00.' },
  { customerName: 'Đỗ Khánh Ngân', customerPhone: '0918102310', numGuests: 4, daysAgo: 0, visitOffsetDays: 1, status: 'PENDING', note: 'Đặt bàn 4 người lúc 12h trưa mai.' },
  { customerName: 'Ngô Minh Quân', customerPhone: '0905102311', numGuests: 6, daysAgo: 0, visitOffsetDays: 2, status: 'PENDING', note: 'Nhóm du lịch 6 người, cần ghép bàn rộng.' },
];

/**
 * Làm sạch dữ liệu kỹ thuật ([Mẫu Ranking]) và bổ sung dữ liệu mẫu thực tế, idempotent
 * (chỉ ghi nếu chưa tồn tại, tuyệt đối không ảnh hưởng tài khoản thật của nhóm).
 */
export async function polishDemoData(): Promise<void> {
  const pool = getPool();

  // 0. Khôi phục tên thật cho các tài khoản của nhóm (phòng lỗi LIKE [..] trước đó)
  const realAccounts: Array<{ email: string; fullName: string }> = [
    { email: 'admin@dananggo.vn', fullName: 'Quản Trị Viên' },
    { email: 'vantutran218@gmail.com', fullName: 'Trần Văn Tú' },
    { email: 'tranvantu10@dtu.edu.vn', fullName: 'Trần Văn An' },
    { email: 'nhat280605@gmail.com', fullName: 'Phạm Văn Nhật' },
    { email: 'partner@dananggo.vn', fullName: 'Đối Tác Mẫu DanangGo' },
    { email: 'doitac@dananggo.vn', fullName: 'Đối Tác Mẫu DanangGo' },
  ];
  for (const acc of realAccounts) {
    await pool
      .request()
      .input('email', sql.VarChar(150), acc.email)
      .input('fullName', sql.NVarChar(100), acc.fullName)
      .query(`UPDATE dbo.users SET full_name = @fullName WHERE email = @email`);
  }

  // Xóa SĐT giả (09052110xx / 09053210xx) từng bị gán nhầm lên tài khoản người dùng thật
  await pool.request().query(`
    UPDATE dbo.users
    SET phone = NULL
    WHERE email NOT LIKE '%@ranking.dananggo.test'
      AND (public_id IS NULL OR public_id NOT LIKE N'KH-DNG-26%')
      AND (phone LIKE '09052110%' OR phone LIKE '09053210%')
  `);

  // 1. Làm sạch tên hiển thị CHỈ của các tài khoản "[Mẫu Ranking]" (dùng CHARINDEX thay vì LIKE [..])
  const rankingUsers = await pool.request().query<{ user_id: number; full_name: string; email: string }>(`
    SELECT user_id, full_name, email
    FROM dbo.users
    WHERE CHARINDEX(N'[Mẫu Ranking]', full_name) > 0
    ORDER BY user_id ASC
  `);

  let reviewerIdx = 0;
  let partnerIdx = 0;
  for (const row of rankingUsers.recordset) {
    const isPartner = row.full_name.includes('Đối tác') || row.email.startsWith('stay');
    const cleanName = isPartner
      ? CLEAN_PARTNER_OWNER_NAMES[partnerIdx++ % CLEAN_PARTNER_OWNER_NAMES.length]
      : CLEAN_REVIEWER_NAMES[reviewerIdx++ % CLEAN_REVIEWER_NAMES.length];
    const cleanPhone = isPartner
      ? `090532${String(1000 + partnerIdx).slice(-4)}`
      : `090521${String(1000 + reviewerIdx).slice(-4)}`;

    await pool
      .request()
      .input('userId', sql.Int, row.user_id)
      .input('fullName', sql.NVarChar(100), cleanName)
      .input('phone', sql.VarChar(20), cleanPhone)
      .query(`
        UPDATE dbo.users
        SET full_name = @fullName,
            phone = COALESCE(NULLIF(LTRIM(RTRIM(phone)), ''), @phone)
        WHERE user_id = @userId
      `);
  }

  // 2. Điền SĐT và MST còn trống cho các partner_profiles đã duyệt
  const emptyPartners = await pool.request().query<{ partner_id: number }>(`
    SELECT partner_id
    FROM dbo.partner_profiles
    WHERE approval_status = 'APPROVED'
      AND (contact_phone IS NULL OR LTRIM(RTRIM(contact_phone)) = '' OR tax_code IS NULL OR LTRIM(RTRIM(tax_code)) = '')
    ORDER BY partner_id ASC
  `);
  for (const p of emptyPartners.recordset) {
    const phone = `023638${String(10000 + (p.partner_id % 89999)).slice(-5)}`;
    const taxCode = `0401${String(100000 + ((p.partner_id * 137) % 899999)).slice(-6)}`;
    await pool
      .request()
      .input('partnerId', sql.Int, p.partner_id)
      .input('phone', sql.VarChar(20), phone)
      .input('taxCode', sql.VarChar(20), taxCode)
      .query(`
        UPDATE dbo.partner_profiles
        SET contact_phone = COALESCE(NULLIF(LTRIM(RTRIM(contact_phone)), ''), @phone),
            tax_code = COALESCE(NULLIF(LTRIM(RTRIM(tax_code)), ''), @taxCode)
        WHERE partner_id = @partnerId
      `);
  }

  // 3. Làm sạch nội dung review CHỈ chứa "[Mẫu Ranking]" hoặc "Đánh giá giả lập" (dùng CHARINDEX)
  const rankingReviews = await pool.request().query<{ review_id: number; rating: number }>(`
    SELECT review_id, rating
    FROM dbo.reviews
    WHERE CHARINDEX(N'[Mẫu Ranking]', comment) > 0
       OR CHARINDEX(N'Đánh giá giả lập', comment) > 0
    ORDER BY review_id ASC
  `);
  for (let i = 0; i < rankingReviews.recordset.length; i += 1) {
    const rev = rankingReviews.recordset[i];
    const poolTexts = rev.rating >= 5 ? NATURAL_REVIEWS_5 : NATURAL_REVIEWS_4;
    const cleanComment = poolTexts[i % poolTexts.length];
    await pool
      .request()
      .input('reviewId', sql.Int, rev.review_id)
      .input('comment', sql.NVarChar(1000), cleanComment)
      .query(`UPDATE dbo.reviews SET comment = @comment WHERE review_id = @reviewId`);
  }

  // 4. Bổ sung 28 người dùng rải đều 7 ngày gần nhất (idempotent theo email)
  const roleRes = await pool.request().query<{ role_id: number }>(`
    SELECT TOP (1) role_id FROM dbo.roles WHERE UPPER(role_name) = 'USER'
  `);
  const userRoleId = roleRes.recordset[0]?.role_id ?? 1;

  const existingDemoUserCount = await pool.request().query<{ cnt: number }>(`
    SELECT COUNT(*) AS cnt FROM dbo.users WHERE public_id LIKE N'KH-DNG-26%'
  `);

  if ((existingDemoUserCount.recordset[0]?.cnt ?? 0) < DEMO_USERS.length) {
    const passwordHash = await bcrypt.hash('User@123456', 10);
    const now = new Date();
    for (const u of DEMO_USERS) {
      const createdAt = new Date(now.getTime() - u.daysAgo * 24 * 60 * 60 * 1000);
      createdAt.setUTCHours(u.hourUtc, 15, 0, 0);
      if (createdAt.getTime() > now.getTime()) {
        createdAt.setTime(now.getTime() - 15 * 60 * 1000);
      }

      await pool
        .request()
        .input('roleId', sql.Int, userRoleId)
        .input('fullName', sql.NVarChar(100), u.name)
        .input('email', sql.VarChar(150), u.email)
        .input('passwordHash', sql.VarChar(255), passwordHash)
        .input('phone', sql.VarChar(20), u.phone)
        .input('publicId', sql.NVarChar(20), u.publicId)
        .input('createdAt', sql.DateTime2, createdAt)
        .query(`
          IF NOT EXISTS (SELECT 1 FROM dbo.users WHERE email = @email)
          BEGIN
            INSERT INTO dbo.users
              (role_id, full_name, email, password_hash, phone, status, created_at, public_id, email_verified, failed_login_count, admin_locked)
            VALUES
              (@roleId, @fullName, @email, @passwordHash, @phone, 'ACTIVE', @createdAt, @publicId, 1, 0, 0);
          END
        `);
    }
  }

  // 5. Bổ sung 13 giao dịch thanh toán gói đối tác rải đều 12 ngày gần nhất (idempotent theo transaction_code)
  const adminRes = await pool.request().query<{ user_id: number }>(`
    SELECT TOP (1) u.user_id
    FROM dbo.users u
    JOIN dbo.roles r ON r.role_id = u.role_id
    WHERE UPPER(r.role_name) = 'ADMIN'
    ORDER BY u.user_id ASC
  `);
  const adminUserId = adminRes.recordset[0]?.user_id ?? null;

  const pkgRes = await pool.request().query<{ package_id: number; package_code: string; name: string }>(`
    SELECT package_id, package_code, name FROM dbo.subscription_packages
  `);
  const pkgByCode = new Map(pkgRes.recordset.map((p) => [p.package_code, p]));

  for (const sub of DEMO_SUBSCRIPTIONS) {
    const pkg = pkgByCode.get(sub.packageCode);
    if (!pkg) continue;

    const partnerRes = await pool
      .request()
      .input('nameLike', sql.NVarChar(120), sub.businessNameLike)
      .query<{ partner_id: number }>(`
        SELECT TOP (1) partner_id FROM dbo.partner_profiles WHERE business_name LIKE @nameLike
      `);
    const partnerId = partnerRes.recordset[0]?.partner_id;
    if (!partnerId) continue;

    const createdAt = new Date(Date.now() - sub.daysAgo * 24 * 60 * 60 * 1000);
    createdAt.setUTCHours(4, 30, 0, 0);
    if (createdAt.getTime() > Date.now()) {
      createdAt.setTime(Date.now() - 20 * 60 * 1000);
    }
    const endDate = new Date(createdAt);
    endDate.setMonth(endDate.getMonth() + sub.durationMonths);

    await pool
      .request()
      .input('txCode', sql.NVarChar(50), sub.txCode)
      .input('partnerId', sql.Int, partnerId)
      .input('packageId', sql.Int, pkg.package_id)
      .input('packageName', sql.NVarChar(100), pkg.name)
      .input('durationMonths', sql.Int, sub.durationMonths)
      .input('price', sql.BigInt, sub.price)
      .input('subStatus', sql.NVarChar(20), sub.status === 'PAID' ? 'ACTIVE' : 'INACTIVE')
      .input('payStatus', sql.NVarChar(20), sub.status)
      .input('payRef', sql.NVarChar(100), sub.status === 'PAID' ? `TPB-${sub.txCode}` : null)
      .input('startDate', sql.DateTime2, sub.status === 'PAID' ? createdAt : null)
      .input('endDate', sql.DateTime2, sub.status === 'PAID' ? endDate : null)
      .input('createdAt', sql.DateTime2, createdAt)
      .input('confirmedBy', sql.Int, sub.status === 'PAID' ? adminUserId : null)
      .input('confirmedAt', sql.DateTime2, sub.status === 'PAID' ? createdAt : null)
      .query(`
        IF NOT EXISTS (SELECT 1 FROM dbo.partner_subscriptions WHERE transaction_code = @txCode)
        BEGIN
          INSERT INTO dbo.partner_subscriptions (
            transaction_code, partner_id, package_id, package_name, duration_months, price,
            subscription_status, payment_status, payment_method, payment_reference,
            start_date, end_date, created_at, confirmed_by, confirmed_at, is_renewal
          )
          VALUES (
            @txCode, @partnerId, @packageId, @packageName, @durationMonths, @price,
            @subStatus, @payStatus, N'BANK_TRANSFER', @payRef,
            @startDate, @endDate, @createdAt, @confirmedBy, @confirmedAt, 0
          );
        END
      `);
  }

  // 6. Bổ sung 8 đơn đặt chỗ cho đối tác mẫu (doitac@dananggo.vn) nếu đối tác chưa có đơn nào
  const demoPartnerRes = await pool.request().query<{ partner_id: number; place_id: number }>(`
    SELECT TOP (1) pp.partner_id, p.place_id
    FROM dbo.partner_profiles pp
    JOIN dbo.users u ON u.user_id = pp.user_id
    JOIN dbo.places p ON p.partner_id = pp.partner_id
    WHERE u.email = 'doitac@dananggo.vn'
    ORDER BY p.place_id ASC
  `);
  const demoTarget = demoPartnerRes.recordset[0];
  if (demoTarget) {
    const existingBookings = await pool
      .request()
      .input('partnerId', sql.Int, demoTarget.partner_id)
      .query<{ cnt: number }>(`
        SELECT COUNT(*) AS cnt
        FROM dbo.bookings b
        JOIN dbo.places p ON p.place_id = b.place_id
        WHERE p.partner_id = @partnerId
      `);

    if ((existingBookings.recordset[0]?.cnt ?? 0) === 0) {
      const sampleUsersRes = await pool.request().query<{ user_id: number }>(`
        SELECT TOP (8) user_id FROM dbo.users WHERE public_id LIKE N'KH-DNG-26%' ORDER BY user_id ASC
      `);
      const sampleUserIds = sampleUsersRes.recordset.map((r) => r.user_id);
      const fallbackUserId = sampleUserIds[0] ?? adminUserId ?? 1;

      for (let i = 0; i < DEMO_PARTNER_BOOKINGS.length; i += 1) {
        const bk = DEMO_PARTNER_BOOKINGS[i];
        const bkUserId = sampleUserIds[i % Math.max(1, sampleUserIds.length)] ?? fallbackUserId;
        const createdAt = new Date(Date.now() - bk.daysAgo * 24 * 60 * 60 * 1000);
        createdAt.setUTCHours(5 + (i % 6), 20, 0, 0);
        if (createdAt.getTime() > Date.now()) {
          createdAt.setTime(Date.now() - 10 * 60 * 1000);
        }
        const visitDate = new Date(Date.now() + bk.visitOffsetDays * 24 * 60 * 60 * 1000);
        const visitDateStr = new Intl.DateTimeFormat('en-CA', {
          timeZone: 'Asia/Ho_Chi_Minh',
          year: 'numeric',
          month: '2-digit',
          day: '2-digit',
        }).format(visitDate);

        const inserted = await pool
          .request()
          .input('userId', sql.Int, bkUserId)
          .input('placeId', sql.Int, demoTarget.place_id)
          .input('status', sql.NVarChar(20), bk.status)
          .input('contactName', sql.NVarChar(100), bk.customerName)
          .input('contactPhone', sql.NVarChar(20), bk.customerPhone)
          .input('note', sql.NVarChar(500), bk.note)
          .input('createdAt', sql.DateTime, createdAt)
          .query<{ booking_id: number }>(`
            INSERT INTO dbo.bookings (
              user_id, place_id, booking_type, status, total_amount,
              contact_name, contact_phone, note, created_at
            )
            OUTPUT INSERTED.booking_id
            VALUES (
              @userId, @placeId, 'TABLE', @status, 0,
              @contactName, @contactPhone, @note, @createdAt
            );
          `);

        const bookingId = inserted.recordset[0]?.booking_id;
        if (bookingId) {
          await pool
            .request()
            .input('bookingId', sql.Int, bookingId)
            .input('qty', sql.Int, bk.numGuests)
            .input('visitDate', sql.Date, visitDateStr)
            .query(`
              INSERT INTO dbo.booking_items (booking_id, quantity, unit_price, visit_date, party_size)
              VALUES (@bookingId, @qty, 0, @visitDate, @qty);
              INSERT INTO dbo.booking_status_logs (booking_id, old_status, new_status, changed_by, changed_at)
              VALUES (@bookingId, NULL, 'PENDING', NULL, GETDATE());
            `);
        }
      }
    }
  }
}
