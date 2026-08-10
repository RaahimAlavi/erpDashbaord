const ordersRepository = require("../repositories/ordersRepository");
const { resolveBranchScope } = require("./dashboardService");

async function listOrders(user, query) {
  const branchId = resolveBranchScope(user);
  return ordersRepository.findOrders(branchId, query);
}

module.exports = { listOrders };
