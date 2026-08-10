const customersService = require("../services/customersService");

async function getCustomers(req, res, next) {
  try {
    const { search, page, limit } = req.query;
    const data = await customersService.listCustomers(req.user, { search, page, limit });
    res.status(200).json({ success: true, data, message: "Customers retrieved successfully" });
  } catch (err) {
    next(err);
  }
}

module.exports = { getCustomers };
