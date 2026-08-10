const { products } = require("./dummyData");

async function findProducts(branchId, { search, page = 1, limit = 20 }) {
  let rows = branchId === null || branchId === undefined ? products : products.filter((p) => p.branchId === branchId);

  if (search) {
    const q = search.toLowerCase();
    rows = rows.filter((p) => p.name.toLowerCase().includes(q) || p.sku.toLowerCase().includes(q));
  }

  const total = rows.length;
  const start = (page - 1) * limit;
  const paged = rows.slice(start, start + limit).map((p) => ({
    ...p,
    revenue: Math.round(p.unitsSold * p.price * 100) / 100,
    stockStatus: p.stock === 0 ? "out_of_stock" : p.stock < 10 ? "low_stock" : "in_stock",
  }));

  return {
    items: paged,
    pagination: { page: Number(page), limit: Number(limit), total, totalPages: Math.ceil(total / limit) },
  };
}

module.exports = { findProducts };
