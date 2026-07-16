import StatCard from "./StatCard";

function DashboardStats({
    score = 0,
    totalFiles = 0,
    issues = [],
}) {
    const severityCount = {
        critical: 0,
        high: 0,
        medium: 0,
        low: 0,
    };

    issues.forEach((issue) => {
        const severity = String(
            issue?.severity || ""
        )
            .trim()
            .toLowerCase();

        if (
            Object.prototype.hasOwnProperty.call(
                severityCount,
                severity
            )
        ) {
            severityCount[severity] += 1;
        }
    });

    const overviewCards = [
        {
            title: "Overall Score",
            value: `${Number(
                score || 0
            ).toFixed(1)}/10`,
            icon: "⭐",
            color: "#7c5cff",
        },
        {
            title: "Files Scanned",
            value: totalFiles,
            icon: "📄",
            color: "#4f7cff",
        },
        {
            title: "Total Issues",
            value: issues.length,
            icon: "⚠️",
            color: "#f59e0b",
        },
    ];

    const severityCards = [
        {
            title: "Critical",
            value: severityCount.critical,
            icon: "🚨",
            color: "#ef4444",
        },
        {
            title: "High",
            value: severityCount.high,
            icon: "🔴",
            color: "#fb7185",
        },
        {
            title: "Medium",
            value: severityCount.medium,
            icon: "🟡",
            color: "#facc15",
        },
        {
            title: "Low",
            value: severityCount.low,
            icon: "🟢",
            color: "#22c55e",
        },
    ];

    return (
        <section className="dashboard-stats">
            <div className="dashboard-stat-row dashboard-stat-row-overview">
                {overviewCards.map((card) => (
                    <StatCard
                        key={card.title}
                        title={card.title}
                        value={card.value}
                        icon={card.icon}
                        color={card.color}
                    />
                ))}
            </div>

            <div className="dashboard-stat-row dashboard-stat-row-severity">
                {severityCards.map((card) => (
                    <StatCard
                        key={card.title}
                        title={card.title}
                        value={card.value}
                        icon={card.icon}
                        color={card.color}
                    />
                ))}
            </div>
        </section>
    );
}

export default DashboardStats;