function IssueCard({ issue }) {
    const severityStyles = {
        critical: {
            label: "Critical",
            color: "#991b1b",
        },
        high: {
            label: "High",
            color: "#ef4444",
        },
        medium: {
            label: "Medium",
            color: "#f59e0b",
        },
        low: {
            label: "Low",
            color: "#10b981",
        },
    };

    const severityKey =
        typeof issue?.severity === "string"
            ? issue.severity.trim().toLowerCase()
            : "low";

    const severity =
        severityStyles[severityKey] ||
        severityStyles.low;

    const lineNumber = Number(issue?.line);

    return (
        <div className="issue-card">
            <span
                className="severity-badge"
                style={{
                    backgroundColor: severity.color,
                }}
            >
                {severity.label}
            </span>

            <h3>
                {issue?.title || "Untitled issue"}
            </h3>

            <p>
                📄 {issue?.file || "Unknown file"}
            </p>

            <p>
                📍{" "}
                {Number.isFinite(lineNumber) &&
                    lineNumber > 0
                    ? `Line ${lineNumber}`
                    : "Line not specified"}
            </p>

            <p>
                {issue?.description ||
                    "No description provided."}
            </p>

            <div className="fix-box">
                <strong>Suggested Fix</strong>

                <p>
                    {issue?.fix ||
                        "No suggested fix provided."}
                </p>
            </div>
        </div>
    );
}

export default IssueCard;