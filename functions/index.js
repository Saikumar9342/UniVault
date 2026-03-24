const functions     = require('firebase-functions');
const admin         = require('firebase-admin');
const { GoogleGenerativeAI } = require('@google/generative-ai');

admin.initializeApp();
const db = admin.firestore();

// ─────────────────────────────────────────────────────────────────────────────
// Gemini AI Chat (callable)
// ─────────────────────────────────────────────────────────────────────────────
exports.askGemini = functions
  .runWith({ secrets: ['GEMINI_API_KEY'] })
  .https.onCall(async (data, context) => {
    if (!context.auth) {
      throw new functions.https.HttpsError('unauthenticated', 'Login required.');
    }

    const { message, context: userContext } = data;
    if (!message || typeof message !== 'string') {
      throw new functions.https.HttpsError('invalid-argument', 'message is required.');
    }

    const apiKey = process.env.GEMINI_API_KEY;
    const genAI  = new GoogleGenerativeAI(apiKey);
    const model  = genAI.getGenerativeModel({ model: 'gemini-2.0-flash' });

    const systemPrompt = `You are UniVault AI, a smart personal finance and life management assistant.
You help users understand their records, track expenses, manage documents, and plan budgets.
Be concise, friendly, and insightful. Format clearly. Use ₹ for Indian currency.
${userContext ? `User context:\n${userContext}` : ''}`;

    const result = await model.generateContent([systemPrompt, message]);
    return { reply: result.response.text() };
  });

// ─────────────────────────────────────────────────────────────────────────────
// Expiry Reminders (scheduled - daily at 9 AM IST)
// ─────────────────────────────────────────────────────────────────────────────
exports.sendExpiryReminders = functions.pubsub
  .schedule('0 3 * * *')   // 3 AM UTC = 8:30 AM IST
  .timeZone('Asia/Kolkata')
  .onRun(async (_context) => {
    const today   = new Date();
    const cutoffs = [1, 3, 7, 14, 30];

    for (const days of cutoffs) {
      const target = new Date(today);
      target.setDate(target.getDate() + days);
      const startOfDay = new Date(target.setHours(0, 0, 0, 0));
      const endOfDay   = new Date(target.setHours(23, 59, 59, 999));

      const snap = await db.collectionGroup('records')
        .where('expiryDate', '>=', admin.firestore.Timestamp.fromDate(startOfDay))
        .where('expiryDate', '<=', admin.firestore.Timestamp.fromDate(endOfDay))
        .get();

      for (const doc of snap.docs) {
        const record = doc.data();
        const uid    = record.userId;

        // Get FCM token
        const userDoc = await db.collection('users').doc(uid).get();
        const token   = userDoc.data()?.fcmToken;

        // Write Firestore notification
        await db.collection('users').doc(uid).collection('notifications').add({
          title:     `⏰ Expiring in ${days} day${days > 1 ? 's' : ''}`,
          message:   `${record.title} expires ${days === 1 ? 'tomorrow' : `in ${days} days`}.`,
          type:      'expiry',
          isRead:    false,
          createdAt: admin.firestore.FieldValue.serverTimestamp(),
        });

        // Push notification
        if (token) {
          await admin.messaging().send({
            token,
            notification: {
              title: `⏰ ${record.title} expiring soon!`,
              body:  `Expires in ${days} day${days > 1 ? 's' : ''}.`,
            },
            data: { type: 'expiry', recordId: doc.id },
          }).catch(console.error);
        }
      }
    }
    console.log('Expiry reminders sent.');
    return null;
  });

// ─────────────────────────────────────────────────────────────────────────────
// Budget Alerts (scheduled - daily at 8 AM IST)
// ─────────────────────────────────────────────────────────────────────────────
exports.checkBudgetAlerts = functions.pubsub
  .schedule('0 2 * * *')   // 2 AM UTC = 7:30 AM IST
  .timeZone('Asia/Kolkata')
  .onRun(async () => {
    const now   = new Date();
    const year  = now.getFullYear();
    const month = String(now.getMonth() + 1).padStart(2, '0');
    const key   = `${year}-${month}`;

    const budgetsSnap = await db.collectionGroup('budgets').get();

    for (const bDoc of budgetsSnap.docs) {
      const budget = bDoc.data();
      if (budget.monthKey !== key) continue;

      const uid = budget.userId;
      const pct = budget.limit > 0 ? (budget.spent / budget.limit) * 100 : 0;

      let alertLevel = null;
      if (pct >= 100)  alertLevel = 'exceeded';
      else if (pct >= 80) alertLevel = 'warning';

      if (!alertLevel) continue;

      const userDoc = await db.collection('users').doc(uid).get();
      const token   = userDoc.data()?.fcmToken;

      await db.collection('users').doc(uid).collection('notifications').add({
        title:   alertLevel === 'exceeded' ? '🚨 Budget Exceeded!' : '⚠️ Budget Warning',
        message: alertLevel === 'exceeded'
          ? `You have exceeded your ${key} budget!`
          : `You have used ${Math.round(pct)}% of your ${key} budget.`,
        type:      'budget',
        isRead:    false,
        createdAt: admin.firestore.FieldValue.serverTimestamp(),
      });

      if (token) {
        await admin.messaging().send({
          token,
          notification: {
            title: alertLevel === 'exceeded' ? '🚨 Budget Exceeded!' : '⚠️ Budget Warning',
            body:  `You've used ${Math.round(pct)}% of your budget.`,
          },
          data: { type: 'budget' },
        }).catch(console.error);
      }
    }
    console.log('Budget alerts processed.');
    return null;
  });

// ─────────────────────────────────────────────────────────────────────────────
// New User Setup (onCreate trigger)
// ─────────────────────────────────────────────────────────────────────────────
exports.onUserCreated = functions.auth.user().onCreate(async (user) => {
  const defaultCategories = [
    { name: 'Food & Dining',  icon: 'restaurant',     color: '#FF6B6B' },
    { name: 'Transport',      icon: 'directions_car',  color: '#4ECDC4' },
    { name: 'Shopping',       icon: 'shopping_bag',    color: '#45B7D1' },
    { name: 'Bills',          icon: 'receipt_long',    color: '#96CEB4' },
    { name: 'Health',         icon: 'health_and_safety', color: '#88D8B0' },
    { name: 'Entertainment',  icon: 'movie',           color: '#FFCC5C' },
    { name: 'Insurance',      icon: 'shield',          color: '#FF6F69' },
    { name: 'Loan / EMI',     icon: 'account_balance', color: '#C5A3FF' },
    { name: 'Other',          icon: 'folder',          color: '#7EC8E3' },
  ];

  const batch = db.batch();
  const catRef = db.collection('users').doc(user.uid).collection('categories');
  for (const cat of defaultCategories) {
    batch.set(catRef.doc(), {
      ...cat,
      userId:    user.uid,
      isDefault: true,
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
    });
  }
  await batch.commit();
  console.log(`Seeded categories for ${user.uid}`);
});
