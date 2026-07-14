const multer = require("multer");
const path = require("path");
const fs = require("fs");
const crypto = require("crypto");

const MAX_UPLOAD_SIZE = 1000 * 1024 * 1024; // 1000 MB

const uploadDirectory = path.join(
    __dirname,
    "../../storage/uploads"
);

fs.mkdirSync(uploadDirectory, {
    recursive: true,
});

const storage = multer.diskStorage({
    destination: (req, file, callback) => {
        callback(null, uploadDirectory);
    },

    filename: (req, file, callback) => {
        const uniqueName =
            `${Date.now()}-${crypto.randomUUID()}.zip`;

        callback(null, uniqueName);
    },
});

const fileFilter = (req, file, callback) => {
    const extension = path
        .extname(file.originalname)
        .toLowerCase();

    if (extension !== ".zip") {
        return callback(
            new Error("Only ZIP files are allowed.")
        );
    }

    callback(null, true);
};

const upload = multer({
    storage,
    fileFilter,
    limits: {
        fileSize: MAX_UPLOAD_SIZE,
        files: 1,
    },
});

module.exports = upload;