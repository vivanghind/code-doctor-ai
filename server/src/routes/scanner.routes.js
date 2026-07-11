const express = require("express");

const router = express.Router();

const { scanProject } = require("../controllers/scanner.controller");

router.get("/:projectId", scanProject);

module.exports = router;