const { customers, orders } = require("./dummyData");

function statsFor(customerId) {
  const customerOrders = orders.filter((o) => o.customerId === customerId && o.status !== "cancelled");
  const totalOrders = customerOrders.length;
  const totalSpending = Math.round(customerOrders.reduce((s, o) => s + o.amount, 0) * 100) / 100;
  const lastOrder = customerOrders.sort((a, b) => (a.date < b.date ? 1 : -1))[0];
  return { totalOrders, totalSpending, lastOrderDate: lastOrder ? lastOrder.date : null };
}

async function findCustomers(branchId, { search, page = 1, limit = 20 }) {
  let rows = branchId === null || branchId === undefined ? customers : customers.filter((c) => c.branchId === branchId);

  if (search) {
    const q = search.toLowerCase();
    rows = rows.filter((c) => c.name.toLowerCase().includes(q) || c.email.toLowerCase().includes(q));
  }

  const total = rows.length;
  const start = (page - 1) * limit;
  const paged = rows.slice(start, start + limit).map((c) => ({ ...c, ...statsFor(c.id) }));

  return {
    items: paged,
    pagination: { page: Number(page), limit: Number(limit), total, totalPages: Math.ceil(total / limit) },
  };
}

module.exports = { findCustomers };
