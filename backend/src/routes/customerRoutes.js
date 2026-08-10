const express = require("express");
const customersController = require("../controllers/customersController");
const authMiddleware = require("../middleware/authMiddleware");

const router = express.Router();
router.use(authMiddleware);
router.get("/", customersController.getCustomers);

module.exports = router;
