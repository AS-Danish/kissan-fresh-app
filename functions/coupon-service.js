const {HttpsError} = require("firebase-functions/v2/https");

function normalizeCouponCode(code) {
  return typeof code === "string" ? code.trim().toUpperCase() : "";
}

function timestampMillis(value) {
  if (!value) return null;
  if (typeof value.toMillis === "function") return value.toMillis();
  if (value instanceof Date) return value.getTime();
  const parsed = Date.parse(value);
  return Number.isFinite(parsed) ? parsed : null;
}

function isPublicCoupon(coupon) { return coupon.visibility !== "secret"; }

function assertCouponWindow(coupon, now = Date.now()) {
  if (!coupon || coupon.isActive !== true) {
    throw new HttpsError("failed-precondition", "The coupon is inactive.");
  }
  const startsAt = timestampMillis(coupon.startsAt);
  const expiresAt = timestampMillis(coupon.expiresAt);
  if (startsAt !== null && now < startsAt) {
    throw new HttpsError("failed-precondition", "The coupon is not active yet.");
  }
  if (expiresAt !== null && now > expiresAt) {
    throw new HttpsError("failed-precondition", "The coupon has expired.");
  }
}

async function readCoupon(reader, db, code, uid) {
  const normalizedCode = normalizeCouponCode(code);
  if (!normalizedCode) throw new HttpsError("invalid-argument", "Coupon code is required.");
  const snapshot = await reader.get(db.collection("coupons")
    .where("code", "==", normalizedCode).limit(1));
  if (snapshot.empty) throw new HttpsError("not-found", "Coupon code is invalid.");
  const couponDoc = snapshot.docs[0];
  const coupon = couponDoc.data();
  assertCouponWindow(coupon);

  let userUsage = 0;
  let usageRef = null;
  const maxUsesPerUser = Number(coupon.maxUsesPerUser || 0);
  if (uid && maxUsesPerUser > 0) {
    usageRef = db.collection("couponUserUsage").doc(`${couponDoc.id}_${uid}`);
    const usageSnap = await reader.get(usageRef);
    userUsage = Number(usageSnap.data()?.usageCount || 0);
    if (!usageSnap.exists) {
      const prior = await reader.get(db.collection("orders")
        .where("userId", "==", uid).where("couponCode", "==", normalizedCode)
        .limit(maxUsesPerUser + 1));
      userUsage = prior.size;
    }
  }

  const totalUsageLimit = Number(coupon.totalUsageLimit || 0);
  const currentUsageCount = Number(coupon.currentUsageCount || 0);
  if (totalUsageLimit > 0 && currentUsageCount >= totalUsageLimit) {
    throw new HttpsError("failed-precondition", "The coupon usage limit has been reached.");
  }
  if (maxUsesPerUser > 0 && userUsage >= maxUsesPerUser) {
    throw new HttpsError("failed-precondition", "You have reached this coupon's usage limit.");
  }
  return {couponDoc, coupon, normalizedCode, usageRef, userUsage};
}

function publicCouponPayload(doc) {
  const data = doc.data();
  return {id: doc.id, code: data.code, discountType: data.discountType,
    discountValue: data.discountValue, applyTo: data.applyTo || "all",
    applicableCategory: data.applicableCategory || null,
    applicableProduct: data.applicableProduct || null,
    applicableProductName: data.applicableProductName || null,
    minOrderValue: data.minOrderValue || 0, maxItemQty: data.maxItemQty || null,
    maxUsesPerUser: data.maxUsesPerUser || null,
    totalUsageLimit: data.totalUsageLimit || null,
    currentUsageCount: data.currentUsageCount || 0, isActive: data.isActive === true,
    productType: data.productType, description: data.description || "",
    startsAt: data.startsAt || null, expiresAt: data.expiresAt || null,
    visibility: data.visibility || "public"};
}

function recordCouponRedemption({transaction, db, admin, couponUse, uid, orderId,
  discountAmount, orderTotal, source = "order", userEmail = null, userName = null}) {
  const {couponDoc, coupon, usageRef, userUsage} = couponUse;
  transaction.update(couponDoc.ref, {
    currentUsageCount: admin.firestore.FieldValue.increment(1),
    updatedAt: admin.firestore.FieldValue.serverTimestamp(),
  });
  if (usageRef) transaction.set(usageRef, {
    couponId: couponDoc.id, couponCode: coupon.code, userId: uid,
    usageCount: userUsage + 1, updatedAt: admin.firestore.FieldValue.serverTimestamp(),
  }, {merge: true});
  transaction.create(db.collection("couponRedemptions").doc(`${couponDoc.id}_${orderId}`), {
    couponId: couponDoc.id, couponCode: coupon.code, userId: uid, orderId,
    discountAmount: Number(discountAmount || 0), orderTotal: Number(orderTotal || 0),
    userEmail: userEmail || null, userName: userName || null,
    source, redeemedAt: admin.firestore.FieldValue.serverTimestamp(),
  });
}

module.exports = {normalizeCouponCode, isPublicCoupon, readCoupon,
  publicCouponPayload, recordCouponRedemption};
