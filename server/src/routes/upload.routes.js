const express = require("express");
const router = express.Router();

const upload = require("../middleware/upload.middleware");
const { uploadProject } = require("../controllers/upload.controller");

router.post("/", upload.single("project"), uploadProject);

module.exports = router;