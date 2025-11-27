const API_URL = import.meta.env.VITE_API_URL || "http://localhost:3000";

document.getElementById("api-url")!.textContent = API_URL;

document.getElementById("test-btn")!.addEventListener("click", async () => {
  const resultDiv = document.getElementById("result")!;
  resultDiv.style.display = "block";

  try {
    resultDiv.innerHTML = `<p>Fetching from <code>${API_URL}</code>...</p>`;
    const response = await fetch(API_URL);
    const data = await response.json();
    resultDiv.innerHTML = `
      <p><strong>Success!</strong></p>
      <pre>${JSON.stringify(data, null, 2)}</pre>
    `;
  } catch (error) {
    resultDiv.innerHTML = `
      <p><strong>Error:</strong> Could not connect to API</p>
      <p>This is expected if no backend is running at ${API_URL}</p>
    `;
  }
});

console.log("Frontend configured with API_URL:", API_URL);
