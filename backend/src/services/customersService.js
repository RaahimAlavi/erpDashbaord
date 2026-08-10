const customersRepository = require("../repositories/customersRepository");
const { resolveBranchScope } = require("./dashboardService");

async function listCustomers(user, query) {
  const branchId = resolveBranchScope(user);
  return customersRepository.findCustomers(branchId, query);
}

module.exports = { listCustomers };
