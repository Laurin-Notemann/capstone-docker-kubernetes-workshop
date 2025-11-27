const API_URL = import.meta.env.VITE_API_URL || "http://localhost:3000";

document.getElementById("api-url")!.textContent = API_URL;

// Health check
document.getElementById("health-btn")!.addEventListener("click", async () => {
  const statusDiv = document.getElementById("status")!;
  try {
    const response = await fetch(`${API_URL}/health`);
    const data = await response.json();
    statusDiv.className = data.status === "healthy" ? "healthy" : "unhealthy";
    statusDiv.innerHTML = `
      <strong>Status:</strong> ${data.status}<br>
      <strong>Database:</strong> ${data.database || "unknown"}<br>
      <strong>Uptime:</strong> ${Math.round(data.uptime || 0)}s
    `;
  } catch (error) {
    statusDiv.className = "unhealthy";
    statusDiv.textContent = `Error: Could not connect to ${API_URL}`;
  }
});

// Initialize database
document.getElementById("init-btn")!.addEventListener("click", async () => {
  const statusP = document.getElementById("init-status")!;
  try {
    const response = await fetch(`${API_URL}/init`, { method: "POST" });
    const data = await response.json();
    statusP.textContent = data.message || "Done";
  } catch (error) {
    statusP.textContent = "Error initializing database";
  }
});

// Record visit
document.getElementById("visit-btn")!.addEventListener("click", async () => {
  const nameInput = document.getElementById("name-input") as HTMLInputElement;
  const name = nameInput.value || "Anonymous";
  try {
    await fetch(`${API_URL}/visits`, {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ name }),
    });
    nameInput.value = "";
    loadVisits();
  } catch (error) {
    console.error("Error recording visit:", error);
  }
});

// Load visits
async function loadVisits() {
  const listDiv = document.getElementById("visits-list")!;
  try {
    const response = await fetch(`${API_URL}/visits`);
    const data = await response.json();
    if (data.visits && data.visits.length > 0) {
      listDiv.innerHTML = data.visits
        .map(
          (v: { visitor_name: string; visit_time: string }) =>
            `<div class="visit-item"><strong>${v.visitor_name}</strong> - ${new Date(v.visit_time).toLocaleString()}</div>`
        )
        .join("");
    } else {
      listDiv.innerHTML = "<p>No visits yet. Initialize the database first.</p>";
    }
  } catch (error) {
    listDiv.innerHTML = "<p>Error loading visits</p>";
  }
}

document.getElementById("load-btn")!.addEventListener("click", loadVisits);
