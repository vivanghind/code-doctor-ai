function IssueStats({ issues = [] }) {
    const counts = issues.reduce(
        (result, issue) => {
            const severity =
                typeof issue?.severity === "string"
                    ? issue.severity.trim().toLowerCase()
                    : "low";

            result.total += 1;

            if (severity === "critical") {
                result.critical += 1;
            } else if (severity === "high") {
                result.high += 1;
            } else if (severity === "medium") {
                result.medium += 1;
            } else {
                result.low += 1;
            }

            return result;
        },
        {
            total: 0,
            critical: 0,
            high: 0,
            medium: 0,
            low: 0,
        }
    );

    if (counts.total === 0) return null;

    return (
        <div className="issue-stats">
            <div className="stat-box">
                <span>Total Issues</span>
                <strong>{counts.total}</strong>
            </div>

            {counts.critical > 0 && (
                <div className="stat-box critical-stat">
                    <span>Critical</span>
                    <strong>{counts.critical}</strong>
                </div>
            )}

            <div className="stat-box high-stat">
                <span>High</span>
                <strong>{counts.high}</strong>
            </div>

            <div className="stat-box medium-stat">
                <span>Medium</span>
                <strong>{counts.medium}</strong>
            </div>

            <div className="stat-box low-stat">
                <span>Low</span>
                <strong>{counts.low}</strong>
            </div>
        </div>
    );
}

export default IssueStats;