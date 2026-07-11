const express = require("express");

const router = express.Router();

const {
    detectProjectTechnology
} = require("../controllers/detector.controller");

router.get("/:projectId", detectProjectTechnology);

module.exports = router;