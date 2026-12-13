# TEAM

Lab 2 done **individually** (no pair). The requirements are the same; the pair-only rules (R2 reviews by the partner, R3 the 35 % split) are replaced by the solo workflow below.

## Owners

| Folder | Owner | Reviewer |
|---|---|---|
| `lib/core/api/` | Bekarys Sharipbay | self (PR) |
| `lib/core/storage/`, `lib/core/state/`, `lib/core/widgets/` | Bekarys Sharipbay | self (PR) |
| `lib/features/countries/` | Bekarys Sharipbay | self (PR) |
| `lib/features/trips/` | Bekarys Sharipbay | self (PR) |
| `lib/features/auth/` | Bekarys Sharipbay | self (PR) |
| `lib/features/settings/`, `lib/features/home/` | Bekarys Sharipbay | self (PR) |
| `test/` | Bekarys Sharipbay | self (PR) |
| release (signing, env, icon, splash) | Bekarys Sharipbay | self (PR) |

## Backend

- Collection: **MockAPI.io**, resource `trips`, base URL `https://<id>.mockapi.io/api/v1` (put the id into `env/local.json` and `env/prod.json`).
- Catalogue: `https://restcountries.com/v3.1`. Login: `https://dummyjson.com/auth/login`.

MockAPI `trips` schema: `countryCode` (string), `countryName` (string), `startDate` (string, ISO date), `endDate` (string, ISO date), `budget` (number), `status` (string: planned / booked / done), `notes` (string), `rating` (number). Remove MockAPI's default `name` / `avatar` / `createdAt` fields.

## Workflow

Branches `feature/<name>`; each feature is merged into `main` through a pull request with a short self-review comment (what changed, how it was tested). Commit messages name the change (`add offline cache for countries`), never `fix`, `wip` or `final`.

## Contributions

Paste `git shortlog -sn -- lab2/` on the day of the defence:

```
TODO
```

## Decisions

See the "Decisions" section of README.md. Owner of every decision: Bekarys Sharipbay.
