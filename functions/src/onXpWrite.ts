import "./admin";
import { onDocumentWritten } from "firebase-functions/v2/firestore";
import { getFirestore } from "firebase-admin/firestore";

const LEADERBOARD_SIZE = 50;

interface LeaderboardEntry {
  uid: string;
  displayName: string;
  xp: number;
}

/**
 * Keeps `leaderboards/global` (top 50 by XP) in sync whenever a user's xp
 * changes, so the client only ever reads one small document instead of
 * querying across all users — see docs/03-tech-architecture.md §1/§2 and
 * firestore.rules, which denies clients write access to this collection
 * entirely (only this function, via the Admin SDK, writes it).
 *
 * Reads-then-writes the single leaderboard doc rather than re-querying the
 * whole users collection on every XP change — cheap at MVP scale (one
 * document, capped at 50 entries) and avoids a full collection scan per
 * lesson completion. Revisit if the user base outgrows a single-document
 * leaderboard (e.g. per-cohort/friends leaderboards, which need a
 * different shape entirely — see the "friends leaderboard" note in
 * docs/01-product-strategy.md).
 */
export const onXpWrite = onDocumentWritten("users/{uid}", async (event) => {
  const before = event.data?.before.data();
  const after = event.data?.after.data();
  if (!after) return; // user doc deleted — leave their old leaderboard
                       // entry to age out naturally rather than doing a
                       // second write here; harmless either way at this
                       // scale.

  const beforeXp = (before?.xp as number | undefined) ?? 0;
  const afterXp = (after.xp as number | undefined) ?? 0;
  if (beforeXp === afterXp) return; // write didn't touch xp — nothing to do

  const uid = event.params.uid;
  const displayName = (after.displayName as string | undefined) ?? "Learner";

  const db = getFirestore();
  const leaderboardRef = db.collection("leaderboards").doc("global");

  await db.runTransaction(async (tx) => {
    const snapshot = await tx.get(leaderboardRef);
    const entries = ((snapshot.data()?.entries as LeaderboardEntry[]) ?? [])
      .filter((e) => e.uid !== uid);

    entries.push({ uid, displayName, xp: afterXp });
    entries.sort((a, b) => b.xp - a.xp);
    entries.length = Math.min(entries.length, LEADERBOARD_SIZE);

    tx.set(leaderboardRef, { entries, updatedAt: new Date() });
  });
});
