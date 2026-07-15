import IssuePieChart from "./IssuePieChart";
import IssueLegend from "./IssueLegend";

function IssueDistribution({
    issues = [],
}) {
    const severityCount = {
        Critical: 0,
        High: 0,
        Medium: 0,
        Low: 0,
    };

    issues.forEach((issue) => {
        const severity = String(
            issue?.severity || ""
        )
            .trim()
            .toLowerCase();

        switch (severity) {
            case "critical":
                severityCount.Critical++;
                break;

            case "high":
                severityCount.High++;
                break;

            case "medium":
                severityCount.Medium++;
                break;

            case "low":
                severityCount.Low++;
                break;

            default:
                break;
        }
    });

    const chartData = Object.entries(
        severityCount
    ).map(([name, value]) => ({
        name,
        value,
    }));

    return (
        <section className="issue-distribution-card">
            <div className="distribution-header">
                <h2>Issue Distribution</h2>

                <p>
                    Visual breakdown of issue
                    severity
                </p>
            </div>

            <div className="distribution-content">
                <IssuePieChart
                    data={chartData}
                />

                <IssueLegend
                    data={chartData}
                />
            </div>
        </section>
    );
}

export default IssueDistribution;