import "./admin";
import { onCall, HttpsError } from "firebase-functions/v2/https";
import { defineSecret } from "firebase-functions/params";
import { getFirestore, FieldValue } from "firebase-admin/firestore";
import Anthropic from "@anthropic-ai/sdk";

// Set once via `firebase functions:secrets:set ANTHROPIC_API_KEY` — never
// committed, never sent to the client. See docs/03-tech-architecture.md
// "AI tutor" bullet: the whole point of this function existing is that the
// key never leaves the server.
const anthropicApiKey = defineSecret("ANTHROPIC_API_KEY");

const FREE_DAILY_LIMIT = 5;
const PRO_DAILY_LIMIT = 200; // generous, but still a real ceiling — "unlimited"
                              // Pro AI help must not mean unlimited API cost,
                              // per the strategy/tech docs' shared warning.

interface AskAiTutorRequest {
  question: string;
  lessonPrompt?: string;
  code?: string;
}

interface AskAiTutorResponse {
  answer: string;
}

const SYSTEM_PROMPT = `You are the in-lesson AI tutor for Devly, a mobile app
teaching people their first Python, JavaScript, or HTML/CSS. The learner is a
beginner. Explain the *why* behind errors and concepts in 2-4 short sentences
— never just hand over a corrected answer, and never go longer than a short
paragraph. If asked something unrelated to the current lesson or to
programming, gently redirect back to the lesson instead of answering it.`;

export const askAiTutor = onCall<AskAiTutorRequest, Promise<AskAiTutorResponse>>(
  {
    secrets: [anthropicApiKey],
    // Requires the client to present a valid Play Integrity attestation —
    // see docs/03-tech-architecture.md "Firebase App Check" bullet. This is
    // the actual enforcement point for that decision, not just a note.
    enforceAppCheck: true,
    cors: false, // native app only, no browser callers
  },
  async (request) => {
    const uid = request.auth?.uid;
    if (!uid) {
      throw new HttpsError("unauthenticated", "Sign-in required.");
    }

    const { question, lessonPrompt, code } = request.data;
    if (!question || question.trim().length === 0) {
      throw new HttpsError("invalid-argument", "question is required.");
    }
    if (question.length > 2000) {
      throw new HttpsError("invalid-argument", "question is too long.");
    }

    await enforceDailyLimit(uid);

    const userMessage = [
      lessonPrompt ? `Lesson: ${lessonPrompt}` : null,
      code ? `Code:\n${code}` : null,
      `Question: ${question}`,
    ]
      .filter(Boolean)
      .join("\n\n");

    const client = new Anthropic({ apiKey: anthropicApiKey.value() });
    const message = await client.messages.create({
      model: "claude-sonnet-5",
      max_tokens: 300,
      system: SYSTEM_PROMPT,
      messages: [{ role: "user", content: userMessage }],
    });

    const answer = message.content
      .filter((block): block is Anthropic.TextBlock => block.type === "text")
      .map((block) => block.text)
      .join("\n")
      .trim();

    return { answer };
  }
);

/**
 * Per-user, per-day counter stored on the user doc itself
 * (`aiUsage: { date, count }`) rather than a subcollection — one extra
 * transactional read/write on the same document we're already touching,
 * no additional collection to manage for a counter this simple.
 */
async function enforceDailyLimit(uid: string): Promise<void> {
  const db = getFirestore();
  const userRef = db.collection("users").doc(uid);
  const today = new Date().toISOString().slice(0, 10); // YYYY-MM-DD, UTC

  await db.runTransaction(async (tx) => {
    const snapshot = await tx.get(userRef);
    const data = snapshot.data() ?? {};
    const isPro = data.isPro === true;
    const limit = isPro ? PRO_DAILY_LIMIT : FREE_DAILY_LIMIT;

    const usage = data.aiUsage as { date?: string; count?: number } | undefined;
    const countToday = usage?.date === today ? usage.count ?? 0 : 0;

    if (countToday >= limit) {
      throw new HttpsError(
        "resource-exhausted",
        isPro
          ? "Daily AI help limit reached — try again tomorrow."
          : "Daily AI help limit reached. Upgrade to Devly Pro for more."
      );
    }

    tx.set(
      userRef,
      { aiUsage: { date: today, count: countToday + 1, updatedAt: FieldValue.serverTimestamp() } },
      { merge: true }
    );
  });
}
