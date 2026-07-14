const express = require("express");

const upload = require(
    "../middleware/upload.middleware"
);

const {
    uploadProject,
} = require(
    "../controllers/upload.controller"
);

const router = express.Router();

router.post(
    "/",
    upload.single("project"),
    uploadProject
);

module.exports = router;