const ordersService = require("../services/ordersService");

async function getOrders(req, res, next) {
  try {
    const { status, from, to, search, page, limit } = req.query;
    const data = await ordersService.listOrders(req.user, { status, from, to, search, page, limit });
    res.status(200).json({ success: true, data, message: "Orders retrieved successfully" });
  } catch (err) {
    next(err);
  }
}

module.exports = { getOrders };
