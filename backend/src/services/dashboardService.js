const dashboardRepository = require("../repositories/dashboardRepository");

// Admin (role === "admin") has branchId === null -> unscoped (sees all branches).
// Everyone else is scoped to their own branchId. This is enforced here, not
// trusted from any client-supplied parameter.
function resolveBranchScope(user) {
  return user.role === "admin" ? null : user.branchId;
}

async function getFullDashboard(user, { trendDays = 30 } = {}) {
  const branchId = resolveBranchScope(user);

  const [summary, salesTrend, recentOrders, topProducts, statusBreakdown, lowStock] =
    await Promise.all([
      dashboardRepository.getSummary(branchId),
      dashboardRepository.getSalesTrend(branchId, trendDays),
      dashboardRepository.getRecentOrders(branchId, 6),
      dashboardRepository.getTopProducts(branchId, 5),
      dashboardRepository.getStatusBreakdown(branchId),
      dashboardRepository.getLowStock(branchId, 4),
    ]);

  return {
    summary,
    salesTrend,
    trendDays,
    recentOrders,
    topProducts,
    statusBreakdown,
    lowStock,
    // Lets the UI label the header with the scope the server actually applied,
    // rather than inferring it from the user object.
    scope: branchId === null ? "All branches" : `Branch #${branchId}`,
  };
}

async function getSummary(user) {
  return dashboardRepository.getSummary(resolveBranchScope(user));
}

async function getSalesTrend(user, days) {
  return dashboardRepository.getSalesTrend(resolveBranchScope(user), days);
}

module.exports = { getFullDashboard, getSummary, getSalesTrend, resolveBranchScope };
