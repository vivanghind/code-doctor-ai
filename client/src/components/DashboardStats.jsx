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

        if (severityCount[severity] !== undefined) {
            severityCount[severity]++;
        }
    });

    const cards = [
        {
            title: "Overall Score",
            value: `${Number(score || 0).toFixed(1)}/10`,
            icon: "⭐",
            color: "#7c5cff",
        },
        {
            title: "Files",
            value: totalFiles,
            icon: "📄",
            color: "#3b82f6",
        },
        {
            title: "Issues",
            value: issues.length,
            icon: "⚠️",
            color: "#f59e0b",
        },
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
            {cards.map((card) => (
                <StatCard
                    key={card.title}
                    title={card.title}
                    value={card.value}
                    icon={card.icon}
                    color={card.color}
                />
            ))}
        </section>
    );
}

export default DashboardStats;