const productsRepository = require("../repositories/productsRepository");
const { resolveBranchScope } = require("./dashboardService");

async function listProducts(user, query) {
  const branchId = resolveBranchScope(user);
  return productsRepository.findProducts(branchId, query);
}

module.exports = { listProducts };
