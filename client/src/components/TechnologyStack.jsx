const ICONS = {
    React: "⚛",
    Node: "🟩",
    Express: "🚂",
    MongoDB: "🍃",
    Vite: "⚡",
    JavaScript: "🟨",
    TypeScript: "🔷",
    HTML: "🌐",
    CSS: "🎨",
    Tailwind: "💨",
    Bootstrap: "🅱",
};

function TechnologyStack({
    technology = {},
}) {
    const technologies = Object.values(
        technology
    ).filter(Boolean);

    return (
        <section className="technology-card">
            <div className="technology-header">
                <h2>Technology Stack</h2>

                <p>
                    Detected technologies in this
                    project.
                </p>
            </div>

            <div className="technology-grid">
                {technologies.length ? (
                    technologies.map((tech) => (
                        <div
                            key={tech}
                            className="technology-chip"
                        >
                            <span>
                                {ICONS[tech] || "💻"}
                            </span>

                            {tech}
                        </div>
                    ))
                ) : (
                    <p>No technologies detected.</p>
                )}
            </div>
        </section>
    );
}

export default TechnologyStack;