const express = require("express");

const router = express.Router();

const {
    getProjectContext
} = require("../controllers/contextBuilder.controller");

router.get("/:projectId", getProjectContext);

module.exports = router;