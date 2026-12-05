export default function Home() {
  return (
    <main style={{ fontFamily: "system-ui", padding: "4rem 2rem", maxWidth: 640, margin: "0 auto" }}>
      <h1>Alexa project</h1>
      <p>Backend for a custom Echo Dot project. Health check: <a href="/api/health">/api/health</a></p>
    </main>
  );
}
