const API_URL =
    "http://localhost:5000";

export const uploadProject = async (
    file
) => {
    const formData = new FormData();

    formData.append("project", file);

    const response = await fetch(
        `${API_URL}/api/upload`,
        {
            method: "POST",
            body: formData,
        }
    );

    const data = await response.json();

    if (!response.ok) {
        throw new Error(
            data.message ||
            data.error ||
            `Upload failed with status ${response.status}.`
        );
    }

    return data;
};