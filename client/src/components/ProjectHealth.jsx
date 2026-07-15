const CATEGORY_LABELS = {
    security: "Security",
    performance: "Performance",
    codeQuality: "Code Quality",
    architecture: "Architecture",
    maintainability: "Maintainability",
};

const normalizeScore = (value) => {
    const score = Number(value);

    if (!Number.isFinite(score)) {
        return 0;
    }

    return Math.max(0, Math.min(10, score));
};

function ProjectHealth({
    score,
    categoryScores = {},
    issues = [],
}) {
    const overallScore = normalizeScore(score);

    let healthLabel = "Needs Attention";
    let healthClass = "health-poor";

    if (overallScore >= 8) {
        healthLabel = "Excellent";
        healthClass = "health-excellent";
    } else if (overallScore >= 6.5) {
        healthLabel = "Good";
        healthClass = "health-good";
    } else if (overallScore >= 5) {
        healthLabel = "Fair";
        healthClass = "health-fair";
    }

    const severityCounts = issues.reduce(
        (counts, issue) => {
            const severity = String(
                issue?.severity || ""
            )
                .trim()
                .toLowerCase();

            if (severity === "critical") {
                counts.critical += 1;
            } else if (severity === "high") {
                counts.high += 1;
            } else if (severity === "medium") {
                counts.medium += 1;
            } else {
                counts.low += 1;
            }

            return counts;
        },
        {
            critical: 0,
            high: 0,
            medium: 0,
            low: 0,
        }
    );

    let riskLevel = "Low";
    let riskClass = "risk-low";

    if (severityCounts.critical > 0) {
        riskLevel = "Critical";
        riskClass = "risk-critical";
    } else if (severityCounts.high >= 2) {
        riskLevel = "High";
        riskClass = "risk-high";
    } else if (
        severityCounts.high > 0 ||
        severityCounts.medium >= 2
    ) {
        riskLevel = "Medium";
        riskClass = "risk-medium";
    }

    const scoreEntries = Object.entries(
        CATEGORY_LABELS
    ).map(([key, label]) => ({
        key,
        label,
        score: normalizeScore(
            categoryScores?.[key]
        ),
    }));

    const topConcern = scoreEntries.reduce(
        (lowest, current) =>
            current.score < lowest.score
                ? current
                : lowest,
        scoreEntries[0] || {
            label: "Not Available",
            score: 0,
        }
    );

    return (
        <section className="project-health-card">
            <div className="project-health-heading">
                <div>
                    <span className="section-label">
                        Project Overview
                    </span>

                    <h2>Project Health</h2>
                </div>

                <span
                    className={`health-status ${healthClass}`}
                >
                    {healthLabel}
                </span>
            </div>

            <div className="project-health-grid">
                <div className="health-metric">
                    <span>Overall Score</span>

                    <strong>
                        {overallScore.toFixed(1)}/10
                    </strong>
                </div>

                <div className="health-metric">
                    <span>Risk Level</span>

                    <strong className={riskClass}>
                        {riskLevel}
                    </strong>
                </div>

                <div className="health-metric">
                    <span>Top Concern</span>

                    <strong>
                        {topConcern.label}
                    </strong>
                </div>

                <div className="health-metric">
                    <span>Lowest Score</span>

                    <strong>
                        {topConcern.score.toFixed(1)}/10
                    </strong>
                </div>
            </div>
        </section>
    );
}

export default ProjectHealth;