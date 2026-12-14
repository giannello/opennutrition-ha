# Changelog

## 0.3.3.1
- Package upstream openNutrition 0.3.3.
- Use an external Postgres app instead of a database inside the container.
- Use live Open Food Facts lookups as the only food source; no bundled seed, no importer, no live USDA or NIH supplement search.
- Add ingress on 8099 and direct access on 3006, with TLS support on the direct port.
- Wait for Postgres at startup and let the app apply migrations automatically.
- Add translated options, documentation, multi-arch CI builds, a smoke test, and upstream release tracking.
- Full upstream notes: <https://github.com/DuarteSantos8/openNutrition/releases/tag/v0.3.3>
