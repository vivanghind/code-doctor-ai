function formatBytes(bytes = 0) {
    if (!bytes) return "0 B";

    const units = ["B", "KB", "MB", "GB"];

    let size = bytes;
    let unit = 0;

    while (size >= 1024 && unit < units.length - 1) {
        size /= 1024;
        unit++;
    }

    return `${size.toFixed(2)} ${units[unit]}`;
}

function ScanStatistics({ data }) {
    const stats = [
        {
            label: "Files",
            value: data.totalFiles ?? 0,
            icon: "📄",
        },
        {
            label: "Folders",
            value: data.totalFolders ?? 0,
            icon: "📂",
        },
        {
            label: "Lines of Code",
            value: data.linesOfCode ?? 0,
            icon: "📝",
        },
        {
            label: "Project Size",
            value: formatBytes(data.totalSize),
            icon: "💾",
        },
        {
            label: "Scan Time",
            value: `${Number(
                data.scanTime || 0
            ).toFixed(2)} sec`,
            icon: "⚡",
        },
    ];

    return (
        <section className="scan-statistics-card">
            <div className="scan-header">
                <h2>Project Statistics</h2>

                <p>
                    Analysis metrics collected
                    during project scanning.
                </p>
            </div>

            <div className="scan-grid">
                {stats.map((item) => (
                    <div
                        key={item.label}
                        className="scan-item"
                    >
                        <div className="scan-icon">
                            {item.icon}
                        </div>

                        <strong>{item.value}</strong>

                        <span>{item.label}</span>
                    </div>
                ))}
            </div>
        </section>
    );
}

export default ScanStatistics;