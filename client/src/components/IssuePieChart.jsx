import {
    PieChart,
    Pie,
    Cell,
    ResponsiveContainer,
    Tooltip,
} from "recharts";

const COLORS = {
    Critical: "#ef4444",
    High: "#f97316",
    Medium: "#facc15",
    Low: "#22c55e",
};

function IssuePieChart({ data }) {
    return (
        <div className="issue-pie-chart">
            <ResponsiveContainer
                width="100%"
                height={280}
            >
                <PieChart>
                    <Pie
                        data={data}
                        dataKey="value"
                        nameKey="name"
                        innerRadius={65}
                        outerRadius={100}
                        paddingAngle={3}
                    >
                        {data.map((entry) => (
                            <Cell
                                key={entry.name}
                                fill={
                                    COLORS[
                                    entry.name
                                    ]
                                }
                            />
                        ))}
                    </Pie>

                    <Tooltip />
                </PieChart>
            </ResponsiveContainer>
        </div>
    );
}

export default IssuePieChart;