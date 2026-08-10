const productsService = require("../services/productsService");

async function getProducts(req, res, next) {
  try {
    const { search, page, limit } = req.query;
    const data = await productsService.listProducts(req.user, { search, page, limit });
    res.status(200).json({ success: true, data, message: "Products retrieved successfully" });
  } catch (err) {
    next(err);
  }
}

module.exports = { getProducts };
