const uploadProject = (req, res) => {
    if (!req.file) {
        return res.status(400).json({
            success: false,
            message: "No ZIP file uploaded."
        });
    }

    return res.status(200).json({
        success: true,
        message: "Project uploaded successfully.",
        file: {
            originalName: req.file.originalname,
            storedName: req.file.filename,
            size: req.file.size,
            mimeType: req.file.mimetype
        }
    });
};

module.exports = {
    uploadProject
};