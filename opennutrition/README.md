# Home Assistant App: OpenNutrition

Self-hosted food, supplement and body-weight tracker, running behind Home Assistant ingress. It
packages the upstream openNutrition standalone server and uses a separate Postgres app for data.

- Barcode scans and explicit searches fetch packaged foods live from Open Food Facts
- Products are cached in your database with provider attribution
- Meal photos, water and supplement reminders, body-weight tracking, and openGym linking
- Passkey (WebAuthn) and password sign-in, invite-only mode, and optional guest-free access
- Direct web access on port 3006 for phone cameras or a reverse proxy

No bundled seed catalogue and no bulk importer are included. Generic, unbranded foods are not
available unless added by users in the app.

The diary lives in the Postgres app. This add-on's `/data` folder holds kept meal photos and app
options. A partial backup must include both apps; uninstalling either app deletes its own data.
See [DOCS.md](DOCS.md#data-and-backups) for details.

Licensed under AGPL-3.0-or-later. See the
[LICENSE](https://github.com/giannello/opennutrition-ha/blob/main/LICENSE) in the repository root.
