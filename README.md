# OpenNutrition App

Home Assistant app that runs the self-hosted [openNutrition](https://github.com/DuarteSantos8/openNutrition)
food, supplement and body-weight tracker behind Home Assistant ingress.

This app uses a **separate Postgres app** for the diary and uses **Open Food Facts** for packaged
food lookups. It ships no seed catalogue and no importer: the first barcode scan or Open Food
Facts search stores the product in your database with attribution.

[![Open your Home Assistant instance and show the app repository.](https://my.home-assistant.io/badges/supervisor_add_addon_repository.svg)](https://my.home-assistant.io/redirect/supervisor_add_addon_repository/?repository_url=https%3A%2F%2Fgithub.com%2Fgiannello%2Fopennutrition-ha)

## Installation

1. In Home Assistant, go to **Settings → Apps → Install app → ⋮ → Repositories**.
2. Add `https://github.com/giannello/opennutrition-ha`.
3. Install the third-party **Postgres 17** app from `https://github.com/alexbelgium/hassio-addons`.
4. Set `POSTGRES_DB=opennutrition`, `POSTGRES_USER=opennutrition`, and a password before starting
   Postgres for the first time.
5. Install **OpenNutrition**, enter the same database values, and set `app_url` to the address you
   use for Home Assistant.
6. Start the app and open it from the sidebar.

> [!IMPORTANT]
> Passkeys (WebAuthn) only work over HTTPS (or `localhost`). If Home Assistant is reached over
> plain `http://` on your LAN, use password sign-in.

## Your data

Accounts, diary entries, sessions, and cached food products are stored in the Postgres app. This
add-on's `/data` folder holds kept meal photos and app options. A full Home Assistant backup
includes both apps; a partial backup must select both. Uninstalling either app deletes its own
data, so create a backup first. See the
[app documentation](opennutrition/DOCS.md#data-and-backups).

## Versioning

The app version mirrors the upstream openNutrition release with a fourth component for our own
packaging revision: `0.3.3.1` is upstream 0.3.3 plus packaging revision 1. Increase the fourth
component for Home Assistant-only fixes; change the first three when packaging a new upstream
release.

## License

This app repository is licensed under the [GNU Affero General Public License v3.0 or later](LICENSE).
It packages upstream [openNutrition](https://github.com/DuarteSantos8/openNutrition), which is
also AGPL-3.0. Open Food Facts data and images carry their own licences.
