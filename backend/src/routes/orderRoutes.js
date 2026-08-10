const express = require("express");
const ordersController = require("../controllers/ordersController");
const authMiddleware = require("../middleware/authMiddleware");

const router = express.Router();

router.use(authMiddleware);
router.get("/", ordersController.getOrders);

module.exports = router;
