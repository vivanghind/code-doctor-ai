function IssueCard({ issue }) {
    const colors = {
        High: "#ef4444",
        Medium: "#f59e0b",
        Low: "#10b981"
    };

    return (
        <div className="issue-card">

            <span
                className="severity-badge"
                style={{
                    background: colors[issue.severity]
                }}
            >
                {issue.severity}
            </span>

            <h3>{issue.title}</h3>

            <p>
                📄 {issue.file}
            </p>

            <p>
                📍 Line {issue.line}
            </p>

            <p>
                {issue.description}
            </p>

            <div className="fix-box">

                <strong>
                    Suggested Fix
                </strong>

                <p>
                    {issue.fix}
                </p>

            </div>

        </div>
    );
}

export default IssueCard;