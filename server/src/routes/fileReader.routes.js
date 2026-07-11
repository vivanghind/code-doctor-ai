const express = require("express");

const router = express.Router();

const {
    readProjectFiles
} = require("../controllers/fileReader.controller");

router.get("/:projectId", readProjectFiles);

module.exports = router;