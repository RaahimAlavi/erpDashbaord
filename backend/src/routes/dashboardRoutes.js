const express = require("express");
const dashboardController = require("../controllers/dashboardController");
const authMiddleware = require("../middleware/authMiddleware");

const router = express.Router();

router.use(authMiddleware);

router.get("/", dashboardController.getDashboard);
router.get("/summary", dashboardController.getSummary);
router.get("/sales", dashboardController.getSalesTrend);

module.exports = router;
