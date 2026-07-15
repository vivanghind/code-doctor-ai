function StatCard({
    title,
    value,
    icon,
    color = "#7c5cff",
}) {
    return (
        <div className="stat-card">
            <div
                className="stat-icon"
                style={{
                    background: `${color}20`,
                    color,
                }}
            >
                {icon}
            </div>

            <div className="stat-content">
                <span>{title}</span>

                <strong>{value}</strong>
            </div>
        </div>
    );
}

export default StatCard;