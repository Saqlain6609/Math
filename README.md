# BookMath AI

## Backend (Render)
- Environment: Docker (or Node, start command: `node server.js`)
- Environment variable: `ANTHROPIC_API_KEY` (set it on Render, never in a file)
- Health check: `https://YOUR-URL/health`

## Android APK
- Built automatically by GitHub Actions (Actions tab > Build Android APK > Run workflow)
- Download the APK from the workflow run's Artifacts section
