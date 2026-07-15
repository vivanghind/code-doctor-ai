import CopyFixButton from "./CopyFixButton";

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
        <article className="issue-card">
            <div className="issue-card-header">
                <span
                    className="severity-badge"
                    style={{
                        backgroundColor: severity.color,
                    }}
                >
                    {severity.label}
                </span>

                <CopyFixButton issue={issue} />
            </div>

            <h3>
                {issue?.title || "Untitled issue"}
            </h3>

            <div className="issue-location">
                <p>
                    📄{" "}
                    {issue?.file || "Unknown file"}
                </p>

                <p>
                    📍{" "}
                    {Number.isFinite(lineNumber) &&
                        lineNumber > 0
                        ? `Line ${lineNumber}`
                        : "Line not specified"}
                </p>
            </div>

            <p className="issue-description">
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
        </article>
    );
}

export default IssueCard;