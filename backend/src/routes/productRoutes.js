const express = require("express");
const productsController = require("../controllers/productsController");
const authMiddleware = require("../middleware/authMiddleware");

const router = express.Router();
router.use(authMiddleware);
router.get("/", productsController.getProducts);

module.exports = router;
