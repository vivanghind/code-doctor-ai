const AdmZip = require("adm-zip");
const fs = require("fs");
const path = require("path");

const extractZip = (zipPath, projectId) => {
    const extractPath = path.join(__dirname, "../workspace", projectId);

    if (!fs.existsSync(extractPath)) {
        fs.mkdirSync(extractPath, { recursive: true });
    }

    const zip = new AdmZip(zipPath);

    zip.extractAllTo(extractPath, true);

    return extractPath;
};

module.exports = {
    extractZip
};