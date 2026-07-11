const express = require("express");

const router = express.Router();

const {
    discoverProjectFiles
} = require("../controllers/fileDiscovery.controller");

router.get("/:projectId", discoverProjectFiles);

module.exports = router;