const functions = require("firebase-functions");
const admin = require("firebase-admin");
admin.initializeApp();

exports.sendNotification = functions.https.onCall(async (data, context) => {
  if (!context.auth) {
    throw new functions.https.HttpsError("unauthenticated", "Sign in required.");
  }

  const userDoc = await admin.firestore().doc(`users/${context.auth.uid}`).get();
  if (!userDoc.exists || userDoc.data().role !== "Lecturer") {
    throw new functions.https.HttpsError("permission-denied", "Only lecturers can send notifications.");
  }

  const fcmToken = data.fcmToken;
  const title = data.title;
  const message = data.message;

  if (!fcmToken || !title || !message) {
    throw new functions.https.HttpsError("invalid-argument", "Missing fields.");
  }

  await admin.messaging().send({
    token: fcmToken,
    notification: { title, body: message },
  });

  return { success: true };
});
