const express = require("express");

const router = express.Router();

const { getPrompt } = require("../controllers/promptBuilder.controller");

router.get("/:projectId", getPrompt);

module.exports = router;