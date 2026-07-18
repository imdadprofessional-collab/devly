import "./admin";
import { onRequest } from "firebase-functions/v2/https";
import { defineSecret } from "firebase-functions/params";
import { getFirestore, FieldValue } from "firebase-admin/firestore";

// RevenueCat signs webhook requests with a bearer token you set both in the
// RevenueCat dashboard (Project Settings → Webhooks) and here via
// `firebase functions:secrets:set REVENUECAT_WEBHOOK_SECRET` — see
// docs/03-tech-architecture.md "Subscriptions/entitlement" bullet.
const webhookSecret = defineSecret("REVENUECAT_WEBHOOK_SECRET");

// The RevenueCat event types that flip Pro on/off. Anything else (renewals
// that don't change entitlement state, billing-issue warnings, etc.) is
// acknowledged but ignored — see
// https://www.revenuecat.com/docs/integrations/webhooks/event-types-and-fields
// for the full list when extending this.
const ENTITLEMENT_GRANTING_EVENTS = new Set([
  "INITIAL_PURCHASE",
  "RENEWAL",
  "UNCANCELLATION",
  "PRODUCT_CHANGE",
]);
const ENTITLEMENT_REVOKING_EVENTS = new Set([
  "CANCELLATION",
  "EXPIRATION",
  "BILLING_ISSUE",
]);

export const revenueCatWebhook = onRequest(
  { secrets: [webhookSecret] },
  async (req, res) => {
    const authHeader = req.get("Authorization");
    if (authHeader !== `Bearer ${webhookSecret.value()}`) {
      res.status(401).send("Unauthorized");
      return;
    }

    const event = req.body?.event;
    const eventType = event?.type as string | undefined;
    // app_user_id is the Firebase uid — set explicitly on the client via
    // `Purchases.logIn(firebaseUid)` when RevenueCat is wired in, so this
    // ID always lines up with a Firestore users/{uid} doc.
    const uid = event?.app_user_id as string | undefined;

    if (!eventType || !uid) {
      res.status(400).send("Missing event type or app_user_id");
      return;
    }

    if (ENTITLEMENT_GRANTING_EVENTS.has(eventType)) {
      await setPro(uid, true);
    } else if (ENTITLEMENT_REVOKING_EVENTS.has(eventType)) {
      await setPro(uid, false);
    }
    // Unrecognized event types are acknowledged (200) without action —
    // RevenueCat retries on non-2xx, and there's nothing to retry here.

    res.status(200).send("OK");
  }
);

async function setPro(uid: string, isPro: boolean): Promise<void> {
  await getFirestore()
    .collection("users")
    .doc(uid)
    .set({ isPro, isProUpdatedAt: FieldValue.serverTimestamp() }, { merge: true });
}
