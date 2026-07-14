function ScoreCard({ score }) {
    if (score === undefined || score === null) {
        return null;
    }

    return (
        <div className="score-card">
            <h2>Overall Score</h2>

            <div className="score-value">
                {score}/10
            </div>

            <progress
                value={score}
                max="10"
            />

        </div>
    );
}

export default ScoreCard;