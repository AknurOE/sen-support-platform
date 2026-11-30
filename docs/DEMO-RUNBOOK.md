# SEN Support Local Demo

This integration is based on the team repository's `origin/main` at `e8770c0`. The runnable implementation comes from [Luun0/demo-v1 at 529cdb6](https://github.com/Luun0/demo-v1/tree/529cdb6). The upstream copyright notice is in `LICENSE`.

## Start

Use Go 1.26.11 or newer, Node 22 or newer, npm and a running Docker Desktop. From the repository root in PowerShell 7:

```powershell
.\run-demo.ps1
```

The script creates local credentials the first time, starts only a loopback PostgreSQL instance on port 55437, builds Go, applies migrations, seeds fictional data, and serves the built frontend at http://127.0.0.1:4173. API readiness is at http://127.0.0.1:18080/readyz. The API runs as `ssp_app` and the migration owner handles audit maintenance. Do not commit `.env` or share the local database. If a compatible PostgreSQL instance already provides the schema owner and `ssp_app` credentials in the local `.env`, use `-UseRunningDatabase`.

All seed users end in `@example.test`. The shared local seed password is `Synthetic-Demo-2026`.

| Account address prefix | Start here |
|---|---|
| `parent1` | Mira Demo, schedule, shared diary, access log and export |
| `specialist1` | Mira Demo, shared and specialists-only diary, schedule |
| `admin` | Users, system audit and child team through its metadata ID |
| `parent2` | Timur Demo, isolated from the first family |

## Show in the presentation

1. Open the guest landing page and sign in as `parent1`.
2. Open Mira's profile. Show the team, schedule and diary. Add a fictional shared observation, edit it, and open the version history. Show the access log and export.
3. Sign in as `specialist1` in a separate browser profile. Open the same diary and show the fictional specialist-only record.
4. Sign in as `admin`. Open Users, Audit and the Team link by child ID. The profile API returns child ID and record timestamps for this role.
5. Show `backend/internal/domain/policy`, `backend/internal/application`, `backend/migrations`, the OpenAPI contract and the frontend API client.
6. Show the integration branch history and the test output. Present this checkout as a local integration.

## Run the checks

In `backend`, point `TEST_DATABASE_URL` at an isolated PostgreSQL owner connection with permission to create temporary databases. Run `go test -count=1 ./...`. Keep that connection separate from any real-data database.

In `frontend`, run `npm run typecheck`, `npm test`, `npm run lint`, `npm run lint:contract`, `npm run build`, and `npm run size:bundle`. Install Chromium with `npx playwright install chromium`, set `VITE_API_PROXY=http://127.0.0.1:18080`, and run `npm run test:e2e` while the seeded API is running.

To stop the demo, close the terminal keeping it alive or stop only the API and web processes listed in `.demo-runtime`. For the Docker database, run `docker compose -p demo-sen-support stop db`. The local data stays available for the next run.
