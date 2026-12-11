import { isMailConfigured, sendEmail } from '../../utils/mailer';
import {
  approvePartner,
  rejectPartner,
  listPartners,
  getPartnerContact,
  listAdminPlaces,
  deleteAdminPlace,
  type AdminPlaceItemRecord,
} from './admin.repository';
import { buildPartnerApprovalEmail, buildPartnerRejectionEmail } from '../../utils/emailTemplates';

async function sendPartnerNotification(
  partnerId: number,
  approved: boolean,
  reason?: string | null,
): Promise<void> {
  const contact = await getPartnerContact(partnerId);
  if (!contact) return;

  if (!isMailConfigured()) {
    // Dev fallback — in ra console
    console.info(
      `[DEV] Partner ${contact.email} ${approved ? 'APPROVED' : 'REJECTED'}${reason ? ` (Reason: ${reason})` : ''}`
    );
    return;
  }

  const { subject, html, text } = approved
    ? buildPartnerApprovalEmail({ userName: contact.full_name, businessName: contact.business_name })
    : buildPartnerRejectionEmail({
        userName: contact.full_name,
        businessName: contact.business_name,
        reason,
      });

  try {
    await sendEmail({ to: contact.email, subject, html, text });
  } catch (err) {
    console.error('[Admin Mail Error] Failed to send partner notification:', err);
    // Không throw — hành động approve/reject đã thành công
  }
}

export async function adminListPartners(status: string | null, limit?: number, offset?: number) {
  return listPartners(status, limit, offset);
}

export async function adminApprovePartner(partnerId: number, adminUserId: number): Promise<boolean> {
  const ok = await approvePartner(partnerId, adminUserId);
  if (ok) {
    await sendPartnerNotification(partnerId, true);
  }
  return ok;
}

export async function adminRejectPartner(
  partnerId: number,
  adminUserId: number,
  reason?: string | null,
): Promise<boolean> {
  const ok = await rejectPartner(partnerId, adminUserId, reason);
  if (ok) {
    await sendPartnerNotification(partnerId, false, reason);
  }
  return ok;
}

export async function adminListPlaces(params: {
  category?: string;
  status?: string;
  search?: string;
}): Promise<AdminPlaceItemRecord[]> {
  return listAdminPlaces(params);
}

export async function adminDeletePlace(placeId: number): Promise<boolean> {
  return deleteAdminPlace(placeId);
}
