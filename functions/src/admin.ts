import { initializeApp, getApps } from "firebase-admin/app";

// Single shared admin app instance — every function file imports this
// instead of calling initializeApp() itself, so it only ever runs once
// per cold start regardless of which functions bundle together.
if (getApps().length === 0) {
  initializeApp();
}
