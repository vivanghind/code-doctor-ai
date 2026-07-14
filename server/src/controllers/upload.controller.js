const fs = require("fs");
const path = require("path");

const {
    extractZip,
} = require("../services/zip.service");

const uploadProject = (req, res) => {
    let zipPath = null;

    try {
        if (!req.file) {
            return res.status(400).json({
                success: false,
                message:
                    "No ZIP file uploaded.",
            });
        }

        zipPath = req.file.path;

        const projectId = path.parse(
            req.file.filename
        ).name;

        const workspacePath = extractZip(
            zipPath,
            projectId
        );

        return res.status(200).json({
            success: true,
            message:
                "Project uploaded and extracted successfully.",
            projectId,
            workspace: workspacePath,
        });
    } catch (error) {
        console.error(
            "Project upload failed:",
            error
        );

        return res.status(500).json({
            success: false,
            message:
                error.message ||
                "Unable to upload and extract project.",
        });
    } finally {
        /*
         * Delete the uploaded ZIP after extraction.
         * The extracted project remains in storage/workspace.
         */
        if (
            zipPath &&
            fs.existsSync(zipPath)
        ) {
            try {
                fs.unlinkSync(zipPath);
            } catch (cleanupError) {
                console.error(
                    "Unable to remove uploaded ZIP:",
                    cleanupError.message
                );
            }
        }
    }
};

module.exports = {
    uploadProject,
};