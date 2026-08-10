/**
 * Aggregation queries for the dashboard. In dummy mode these compute over
 * the in-memory arrays; in real mode they become SQL like:
 *   SELECT SUM(amount) FROM orders WHERE status != 'cancelled' AND branch_id = ?
 * with the same branchId-scoping pattern applied via WHERE clauses.
 */

const { orders, customers, products } = require("./dummyData");

function scopeByBranch(rows, branchId) {
  // branchId === null means admin (no scoping - sees everything)
  if (branchId === null || branchId === undefined) return rows;
  return rows.filter((r) => r.branchId === branchId);
}

/**
 * Date keys are produced the same way they are in dummyData (toISOString),
 * so comparisons are string-equality and never drift across timezones the
 * way subtracting parsed Dates can.
 */
function dayKey(date) {
  return date.toISOString().slice(0, 10);
}

function keysForWindow({ days, endingDaysAgo = 0 }) {
  const keys = new Set();
  const today = new Date();
  for (let i = 0; i < days; i++) {
    const d = new Date(today);
    d.setDate(d.getDate() - endingDaysAgo - i);
    keys.add(dayKey(d));
  }
  return keys;
}

function sumAmount(rows) {
  return Math.round(rows.reduce((sum, r) => sum + r.amount, 0) * 100) / 100;
}

function sumProfit(rows) {
  const value = rows.reduce((sum, r) => sum + (r.amount - (r.cost ?? 0)), 0);
  return Math.round(value * 100) / 100;
}

/** Percentage change, rounded to 1dp. Null when there's no baseline to compare. */
function percentChange(current, previous) {
  if (!previous) return null;
  return Math.round(((current - previous) / previous) * 1000) / 10;
}

async function getSummary(branchId) {
  const scoped = scopeByBranch(orders, branchId);
  const today = new Date();

  const nonCancelled = scoped.filter((o) => o.status !== "cancelled");

  const todayKeys = keysForWindow({ days: 1 });
  const weekKeys = keysForWindow({ days: 7 });
  const monthKeys = keysForWindow({ days: 30 });
  const prevMonthKeys = keysForWindow({ days: 30, endingDaysAgo: 30 });
  const prevWeekKeys = keysForWindow({ days: 7, endingDaysAgo: 7 });

  const totalSales = sumAmount(nonCancelled);
  const todaySales = sumAmount(nonCancelled.filter((o) => todayKeys.has(o.date)));
  const weekSales = sumAmount(nonCancelled.filter((o) => weekKeys.has(o.date)));
  const monthOrders = nonCancelled.filter((o) => monthKeys.has(o.date));
  const monthSales = sumAmount(monthOrders);

  const prevMonthOrders = nonCancelled.filter((o) => prevMonthKeys.has(o.date));
  const prevMonthSales = sumAmount(prevMonthOrders);
  const prevWeekSales = sumAmount(nonCancelled.filter((o) => prevWeekKeys.has(o.date)));

  const totalOrders = scoped.length;
  const pendingOrders = scoped.filter(
    (o) => o.status === "pending" || o.status === "processing"
  ).length;
  const completedOrders = scoped.filter((o) => o.status === "delivered").length;

  const totalCustomers =
    branchId === null || branchId === undefined
      ? customers.length
      : customers.filter((c) => c.branchId === branchId).length;

  // Derived from each line's actual cost, not a flat assumed margin.
  const profit = sumProfit(nonCancelled);
  const monthProfit = sumProfit(monthOrders);
  const prevMonthProfit = sumProfit(prevMonthOrders);

  const marginPct = totalSales
    ? Math.round((profit / totalSales) * 1000) / 10
    : 0;

  const activeCustomerIds = new Set(monthOrders.map((o) => o.customerId));

  return {
    totalSales,
    todaySales,
    weekSales,
    monthSales,
    totalOrders,
    pendingOrders,
    completedOrders,
    totalCustomers,
    profit,
    marginPct,
    activeCustomersInScope: activeCustomerIds.size,
    averageOrderValue: nonCancelled.length
      ? Math.round((totalSales / nonCancelled.length) * 100) / 100
      : 0,

    // Period-over-period movement, so the UI can show trend chips instead of
    // bare numbers with no sense of direction.
    deltas: {
      monthSalesPct: percentChange(monthSales, prevMonthSales),
      weekSalesPct: percentChange(weekSales, prevWeekSales),
      monthOrdersPct: percentChange(monthOrders.length, prevMonthOrders.length),
      monthProfitPct: percentChange(monthProfit, prevMonthProfit),
    },
  };
}

async function getSalesTrend(branchId, days = 30) {
  const scoped = scopeByBranch(orders, branchId).filter((o) => o.status !== "cancelled");
  const today = new Date();
  const byDate = {};

  for (let i = days - 1; i >= 0; i--) {
    const d = new Date(today);
    d.setDate(d.getDate() - i);
    byDate[dayKey(d)] = 0;
  }

  scoped.forEach((o) => {
    if (byDate[o.date] !== undefined) {
      byDate[o.date] += o.amount;
    }
  });

  return Object.entries(byDate).map(([date, total]) => ({
    date,
    total: Math.round(total * 100) / 100,
  }));
}

async function getRecentOrders(branchId, limit = 10) {
  const scoped = scopeByBranch(orders, branchId);
  return [...scoped]
    .sort((a, b) => b.id - a.id)
    .slice(0, limit)
    .map((o) => ({
      id: o.id,
      customerName: o.customerName,
      productName: o.productName,
      amount: o.amount,
      status: o.status,
      date: o.date,
    }));
}

/** Ranked by revenue actually booked in orders, not by a static units figure. */
async function getTopProducts(branchId, limit = 5) {
  const scopedOrders = scopeByBranch(orders, branchId).filter((o) => o.status !== "cancelled");

  const byProduct = new Map();
  scopedOrders.forEach((o) => {
    const entry = byProduct.get(o.productId) ?? { unitsSold: 0, revenue: 0 };
    entry.unitsSold += o.quantity;
    entry.revenue += o.amount;
    byProduct.set(o.productId, entry);
  });

  return [...byProduct.entries()]
    .map(([productId, stats]) => {
      const product = products.find((p) => p.id === productId);
      return {
        id: productId,
        name: product ? product.name : `Product #${productId}`,
        category: product ? product.category : null,
        unitsSold: stats.unitsSold,
        revenue: Math.round(stats.revenue * 100) / 100,
      };
    })
    .sort((a, b) => b.revenue - a.revenue)
    .slice(0, limit);
}

/** Order pipeline composition - feeds the status breakdown bar. */
async function getStatusBreakdown(branchId) {
  const scoped = scopeByBranch(orders, branchId);
  const statuses = ["pending", "processing", "delivered", "cancelled"];

  return statuses.map((status) => {
    const rows = scoped.filter((o) => o.status === status);
    return {
      status,
      count: rows.length,
      amount: sumAmount(rows),
      percentage: scoped.length
        ? Math.round((rows.length / scoped.length) * 1000) / 10
        : 0,
    };
  });
}

/** Products at or below their reorder level - an ERP dashboard's action item. */
async function getLowStock(branchId, limit = 5) {
  const scopedProducts =
    branchId === null || branchId === undefined
      ? products
      : products.filter((p) => p.branchId === branchId);

  return scopedProducts
    .filter((p) => p.stock <= p.reorderLevel)
    .sort((a, b) => a.stock - b.stock)
    .slice(0, limit)
    .map((p) => ({
      id: p.id,
      name: p.name,
      sku: p.sku,
      stock: p.stock,
      reorderLevel: p.reorderLevel,
      isOutOfStock: p.stock === 0,
    }));
}

module.exports = {
  getSummary,
  getSalesTrend,
  getRecentOrders,
  getTopProducts,
  getStatusBreakdown,
  getLowStock,
};
