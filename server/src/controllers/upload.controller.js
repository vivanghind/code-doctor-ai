const path = require("path");
const { extractZip } = require("../services/zip.service");

const uploadProject = (req, res) => {
    if (!req.file) {
        return res.status(400).json({
            success: false,
            message: "No ZIP file uploaded."
        });
    }

    // Full path of uploaded ZIP
    const zipPath = path.join(__dirname, "../uploads", req.file.filename);

    // Project ID = uploaded filename without .zip
    const projectId = req.file.filename.replace(".zip", "");

    // Extract ZIP
    const workspacePath = extractZip(zipPath, projectId);

    return res.status(200).json({
        success: true,
        message: "Project uploaded and extracted successfully.",
        projectId,
        workspace: workspacePath
    });
};

module.exports = {
    uploadProject
};