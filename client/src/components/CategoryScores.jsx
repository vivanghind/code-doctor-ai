const SCORE_LABELS = {
    security: "Security",
    performance: "Performance",
    codeQuality: "Code Quality",
    architecture: "Architecture",
    maintainability: "Maintainability",
};

function CategoryScores({ scores }) {
    if (!scores || typeof scores !== "object") {
        return null;
    }

    const scoreEntries = Object.entries(SCORE_LABELS);

    return (
        <div className="category-scores">
            <h2>Category Scores</h2>

            <div className="category-score-grid">
                {scoreEntries.map(([key, label]) => {
                    const numericScore = Number(scores[key]);

                    const safeScore = Number.isFinite(
                        numericScore
                    )
                        ? Math.max(
                            0,
                            Math.min(10, numericScore)
                        )
                        : 0;

                    return (
                        <div
                            className="category-score-card"
                            key={key}
                        >
                            <div className="category-score-header">
                                <span>{label}</span>

                                <strong>
                                    {safeScore.toFixed(1)}/10
                                </strong>
                            </div>

                            <progress
                                value={safeScore}
                                max="10"
                            />
                        </div>
                    );
                })}
            </div>
        </div>
    );
}

export default CategoryScores;