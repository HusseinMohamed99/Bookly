# Raff — optional account & cloud sync setup (owner steps)

The app is guest-first: everything works signed out. Sync activates only
after these one-time console steps in the Firebase project `raff-cc603`
(Spark/free plan is enough) and a build that carries the existing
`FIREBASE_*` dart-defines. Until then the Settings account section shows
an honest "not enabled in this build" note and nothing breaks.

1. Firebase console → Authentication → Get started → Sign-in method →
   enable **Email/Password**.
2. Firebase console → Firestore Database → Create database →
   **Production mode**, choose the closest region.
3. Firestore → Rules → replace the contents with this repo's
   `firestore.rules` → Publish. (Owner-only: each user reads/writes only
   `users/{their uid}`.)
4. Build with the same dart-defines as today (`FIREBASE_API_KEY`,
   `FIREBASE_APP_ID`, `FIREBASE_MESSAGING_SENDER_ID`,
   `FIREBASE_PROJECT_ID=raff-cc603`). No new secrets are introduced;
   never commit their values.

What syncs: library books (status, note, personal rating, progress,
shelf membership), custom shelves, the yearly goal, and reader page
highlights/notes — merged last-write-wins per book/highlight. Update
the app on every device: a build older than 2.6.1 syncing afterwards
rewrites the document without the highlights key. Downloaded files and the API key never sync.
Deleting the account in Settings deletes the synced document and the
auth user; on-device data is erased separately via "Erase all my data".
