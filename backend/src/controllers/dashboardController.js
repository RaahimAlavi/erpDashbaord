const dashboardService = require("../services/dashboardService");

/** Only these windows are offered, so a client can't request 100k days. */
const ALLOWED_TREND_DAYS = [7, 30, 90];

async function getDashboard(req, res, next) {
  try {
    const requested = Number(req.query.days);
    const trendDays = ALLOWED_TREND_DAYS.includes(requested) ? requested : 30;

    const data = await dashboardService.getFullDashboard(req.user, { trendDays });
    res.status(200).json({ success: true, data, message: "Dashboard data retrieved successfully" });
  } catch (err) {
    next(err);
  }
}

async function getSummary(req, res, next) {
  try {
    const data = await dashboardService.getSummary(req.user);
    res.status(200).json({ success: true, data, message: "Summary retrieved successfully" });
  } catch (err) {
    next(err);
  }
}

async function getSalesTrend(req, res, next) {
  try {
    const days = req.query.days ? Number(req.query.days) : 30;
    const data = await dashboardService.getSalesTrend(req.user, days);
    res.status(200).json({ success: true, data, message: "Sales trend retrieved successfully" });
  } catch (err) {
    next(err);
  }
}

module.exports = { getDashboard, getSummary, getSalesTrend };
