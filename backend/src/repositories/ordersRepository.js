const { orders } = require("./dummyData");

async function findOrders(branchId, { status, from, to, search, page = 1, limit = 20 }) {
  let rows = branchId === null || branchId === undefined ? orders : orders.filter((o) => o.branchId === branchId);

  if (status) rows = rows.filter((o) => o.status === status);
  if (from) rows = rows.filter((o) => o.date >= from);
  if (to) rows = rows.filter((o) => o.date <= to);
  if (search) {
    const q = search.toLowerCase();
    rows = rows.filter(
      (o) => o.customerName.toLowerCase().includes(q) || String(o.id).includes(q)
    );
  }

  rows = [...rows].sort((a, b) => b.id - a.id);

  const total = rows.length;
  const start = (page - 1) * limit;
  const paged = rows.slice(start, start + limit);

  return {
    items: paged,
    pagination: { page: Number(page), limit: Number(limit), total, totalPages: Math.ceil(total / limit) },
  };
}

module.exports = { findOrders };
