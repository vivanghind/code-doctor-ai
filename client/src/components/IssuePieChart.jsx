import {
    Cell,
    Pie,
    PieChart,
    ResponsiveContainer,
    Tooltip,
} from "recharts";

const COLORS = {
    Critical: "#ff3b5c",
    High: "#ff7a18",
    Medium: "#ffd43b",
    Low: "#20d99a",
};

function IssuePieChart({ data = [] }) {
    const visibleData = data.filter(
        (item) => Number(item?.value) > 0
    );

    const totalIssues = visibleData.reduce(
        (total, item) =>
            total + Number(item.value || 0),
        0
    );

    if (totalIssues === 0) {
        return (
            <div className="issue-pie-empty">
                <strong>0</strong>
                <span>No issues detected</span>
            </div>
        );
    }

    return (
        <div className="issue-pie-chart">
            <ResponsiveContainer
                width="100%"
                height={310}
            >
                <PieChart>
                    <Pie
                        data={visibleData}
                        dataKey="value"
                        nameKey="name"
                        cx="50%"
                        cy="50%"
                        innerRadius={72}
                        outerRadius={112}
                        paddingAngle={4}
                        minAngle={8}
                        stroke="#0d1224"
                        strokeWidth={4}
                        animationDuration={900}
                        isAnimationActive
                    >
                        {visibleData.map((entry) => (
                            <Cell
                                key={entry.name}
                                fill={
                                    COLORS[entry.name] ||
                                    "#7c5cff"
                                }
                            />
                        ))}
                    </Pie>

                    <Tooltip
                        formatter={(value, name) => [
                            `${value} ${Number(value) === 1
                                ? "issue"
                                : "issues"
                            }`,
                            name,
                        ]}
                        contentStyle={{
                            border: "1px solid #414a73",
                            borderRadius: "12px",
                            background: "#151a2d",
                            color: "#ffffff",
                            boxShadow:
                                "0 14px 35px rgba(0, 0, 0, 0.4)",
                        }}
                        itemStyle={{
                            color: "#ffffff",
                        }}
                        labelStyle={{
                            color: "#aeb7d4",
                        }}
                    />
                </PieChart>
            </ResponsiveContainer>

            <div className="issue-pie-center">
                <strong>{totalIssues}</strong>
                <span>
                    {totalIssues === 1
                        ? "Issue"
                        : "Issues"}
                </span>
            </div>
        </div>
    );
}

export default IssuePieChart;