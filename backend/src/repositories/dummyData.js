/**
 * DUMMY / TESTING DATA ONLY.
 *
 * Simulates what the real SQL database will return. Once the real schema is
 * provided, repositories/*.js get rewritten to run actual SQL against
 * src/config/database.js and this file goes away. The shape of every object
 * here mirrors the columns the API contract already exposes, so that swap
 * shouldn't require touching the Flutter app.
 *
 * Users below have different roles/branches to exercise the authorization
 * logic (a non-admin only sees their own branch's data).
 *
 * NOTE: passwords are bcrypt hashes of the plaintext shown in the comment.
 */

const bcrypt = require("bcryptjs");

const passwordHash = bcrypt.hashSync("Password123!", 10);

/**
 * Deterministic PRNG (mulberry32).
 *
 * Math.random() would regenerate different figures on every server restart,
 * so a client demo would show different revenue each time it was opened and
 * screenshots would never match the running app. A fixed seed keeps the
 * dataset stable while still looking organic.
 */
function createRandom(seed) {
  let a = seed;
  return function random() {
    a |= 0;
    a = (a + 0x6d2b79f5) | 0;
    let t = Math.imul(a ^ (a >>> 15), 1 | a);
    t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t;
    return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
  };
}

const rand = createRandom(20260810);

const pick = (arr) => arr[Math.floor(rand() * arr.length)];
const between = (min, max) => min + Math.floor(rand() * (max - min + 1));
const round2 = (n) => Math.round(n * 100) / 100;

const users = [
  {
    id: 1,
    name: "Admin User",
    email: "admin@example.com",
    passwordHash,
    role: "admin",
    branchId: null, // admin sees all branches
  },
  {
    id: 2,
    name: "Ayesha Raza",
    email: "userA@example.com",
    passwordHash,
    role: "manager",
    branchId: 1, // Karachi branch
  },
  {
    id: 3,
    name: "Bilal Ahmed",
    email: "userB@example.com",
    passwordHash,
    role: "manager",
    branchId: 2, // Lahore branch
  },
];

const branches = [
  { id: 1, name: "Karachi Branch" },
  { id: 2, name: "Lahore Branch" },
];

const customers = [
  { id: 1, branchId: 1, name: "John Doe", email: "john@doe.com", phone: "0300-1234567", company: "Doe Trading Co." },
  { id: 2, branchId: 1, name: "Ali Khan", email: "ali@khan.com", phone: "0301-2345678", company: "Khan Enterprises" },
  { id: 3, branchId: 2, name: "Sara Malik", email: "sara@malik.com", phone: "0302-3456789", company: "Malik & Sons" },
  { id: 4, branchId: 2, name: "Usman Tariq", email: "usman@tariq.com", phone: "0303-4567890", company: "Tariq Logistics" },
  { id: 5, branchId: 1, name: "Fatima Noor", email: "fatima@noor.com", phone: "0304-5678901", company: "Noor Retail" },
  { id: 6, branchId: 1, name: "Hassan Sheikh", email: "hassan@sheikh.com", phone: "0305-6789012", company: "Sheikh Hardware" },
  { id: 7, branchId: 1, name: "Zainab Iqbal", email: "zainab@iqbal.com", phone: "0306-7890123", company: "Iqbal Distributors" },
  { id: 8, branchId: 2, name: "Omar Farooq", email: "omar@farooq.com", phone: "0307-8901234", company: "Farooq Traders" },
  { id: 9, branchId: 2, name: "Hina Baig", email: "hina@baig.com", phone: "0308-9012345", company: "Baig Supplies" },
  { id: 10, branchId: 2, name: "Danish Qureshi", email: "danish@qureshi.com", phone: "0309-0123456", company: "Qureshi Group" },
  { id: 11, branchId: 1, name: "Maryam Siddiqui", email: "maryam@siddiqui.com", phone: "0310-1234567", company: "Siddiqui Office Mart" },
  { id: 12, branchId: 2, name: "Bilal Zafar", email: "bilalz@zafar.com", phone: "0311-2345678", company: "Zafar Systems" },
];

/**
 * `cost` drives the real margin calculation - previously profit was a flat
 * 30% of revenue, which looked plausible but was not derived from anything.
 */
const products = [
  { id: 1, branchId: 1, name: "Wireless Mouse", sku: "WM-001", price: 15, cost: 9.2, stock: 120, reorderLevel: 40, category: "Accessories" },
  { id: 2, branchId: 1, name: "Mechanical Keyboard", sku: "MK-002", price: 55, cost: 34.5, stock: 40, reorderLevel: 25, category: "Accessories" },
  { id: 3, branchId: 2, name: '27" 4K Monitor', sku: "MN-003", price: 210, cost: 158.0, stock: 15, reorderLevel: 20, category: "Displays" },
  { id: 4, branchId: 2, name: "USB-C Hub", sku: "UH-004", price: 30, cost: 17.4, stock: 5, reorderLevel: 20, category: "Accessories" },
  { id: 5, branchId: 1, name: "Laptop Stand", sku: "LS-005", price: 25, cost: 13.75, stock: 0, reorderLevel: 15, category: "Office" },
  { id: 6, branchId: 1, name: "Noise-Cancelling Headset", sku: "NH-006", price: 120, cost: 82.0, stock: 62, reorderLevel: 20, category: "Audio" },
  { id: 7, branchId: 1, name: "1080p Webcam", sku: "WC-007", price: 45, cost: 28.5, stock: 88, reorderLevel: 30, category: "Accessories" },
  { id: 8, branchId: 2, name: "Ergonomic Chair", sku: "EC-008", price: 260, cost: 181.0, stock: 12, reorderLevel: 10, category: "Office" },
  { id: 9, branchId: 2, name: "Standing Desk", sku: "SD-009", price: 430, cost: 312.0, stock: 7, reorderLevel: 8, category: "Office" },
  { id: 10, branchId: 2, name: "Docking Station", sku: "DS-010", price: 165, cost: 118.0, stock: 34, reorderLevel: 15, category: "Accessories" },
  { id: 11, branchId: 1, name: "Portable SSD 1TB", sku: "SS-011", price: 95, cost: 67.0, stock: 51, reorderLevel: 25, category: "Storage" },
  { id: 12, branchId: 1, name: "Laser Printer", sku: "LP-012", price: 185, cost: 139.0, stock: 9, reorderLevel: 12, category: "Office" },
  { id: 13, branchId: 2, name: "Conference Speaker", sku: "CS-013", price: 140, cost: 96.5, stock: 23, reorderLevel: 12, category: "Audio" },
  { id: 14, branchId: 2, name: "Ultrawide Monitor", sku: "UW-014", price: 520, cost: 398.0, stock: 4, reorderLevel: 6, category: "Displays" },
];

const DAYS_OF_HISTORY = 120;

/**
 * Builds order history with a mild upward trend and a weekly rhythm, so the
 * sales chart has a believable shape instead of uniform noise. Weekends dip;
 * volume grows ~35% across the window.
 */
function generateOrders() {
  const orders = [];
  let id = 1000;
  const today = new Date();

  for (let daysAgo = DAYS_OF_HISTORY - 1; daysAgo >= 0; daysAgo--) {
    const date = new Date(today);
    date.setDate(date.getDate() - daysAgo);
    const dateStr = date.toISOString().slice(0, 10);

    const progress = (DAYS_OF_HISTORY - 1 - daysAgo) / (DAYS_OF_HISTORY - 1);
    const growth = 1 + progress * 0.35;

    const dayOfWeek = date.getDay(); // 0 Sun .. 6 Sat
    const weekendFactor = dayOfWeek === 0 ? 0.45 : dayOfWeek === 6 ? 0.7 : 1;

    const baseVolume = 5 * growth * weekendFactor;
    const ordersToday = Math.max(1, Math.round(baseVolume + (rand() - 0.5) * 3));

    for (let i = 0; i < ordersToday; i++) {
      id += 1;

      const branchId = rand() > 0.48 ? 1 : 2;
      const customer = pick(customers.filter((c) => c.branchId === branchId));
      const product = pick(products.filter((p) => p.branchId === branchId));
      const quantity = between(1, 4);
      const amount = round2(product.price * quantity);

      // Recent orders skew toward "not yet delivered" - older ones have had
      // time to settle. Uniform random statuses made the pipeline look wrong.
      let status;
      const roll = rand();
      if (daysAgo <= 2) {
        status = roll < 0.5 ? "pending" : roll < 0.85 ? "processing" : "delivered";
      } else if (daysAgo <= 7) {
        status = roll < 0.15 ? "pending" : roll < 0.45 ? "processing" : roll < 0.94 ? "delivered" : "cancelled";
      } else {
        status = roll < 0.9 ? "delivered" : roll < 0.96 ? "cancelled" : "processing";
      }

      orders.push({
        id,
        branchId,
        customerId: customer.id,
        customerName: customer.name,
        productId: product.id,
        productName: product.name,
        quantity,
        amount,
        cost: round2(product.cost * quantity),
        status,
        paymentStatus:
          status === "delivered" ? "paid" : status === "cancelled" ? "refunded" : "unpaid",
        date: dateStr,
      });
    }
  }

  return orders;
}

const orders = generateOrders();

/**
 * unitsSold is derived from the generated orders rather than hardcoded, so
 * "top products" agrees with the order list instead of contradicting it.
 */
products.forEach((product) => {
  const sold = orders
    .filter((o) => o.productId === product.id && o.status !== "cancelled")
    .reduce((sum, o) => sum + o.quantity, 0);
  product.unitsSold = sold;
});

module.exports = { users, branches, customers, products, orders, DAYS_OF_HISTORY };
