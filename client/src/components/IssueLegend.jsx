const COLORS = {
    Critical: "#ef4444",
    High: "#f97316",
    Medium: "#facc15",
    Low: "#22c55e",
};

function IssueLegend({ data }) {
    return (
        <div className="issue-legend">
            {data.map((item) => (
                <div
                    key={item.name}
                    className="legend-item"
                >
                    <span
                        className="legend-dot"
                        style={{
                            background:
                                COLORS[
                                item.name
                                ],
                        }}
                    />

                    <span>
                        {item.name}
                    </span>

                    <strong>
                        {item.value}
                    </strong>
                </div>
            ))}
        </div>
    );
}

export default IssueLegend;