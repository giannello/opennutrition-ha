# Home Assistant App: OpenNutrition

OpenNutrition is a self-hosted food, supplement and body-weight tracker. This app packages the
upstream [openNutrition](https://github.com/DuarteSantos8/openNutrition) standalone server behind
Home Assistant ingress. The diary lives in a **separate Postgres app**; this container only runs
the web server and nginx.

Food data comes from **Open Food Facts live lookups**. There is no bundled seed and no bulk
importer. The first scan of a barcode (or an explicit Open Food Facts search) fetches the product,
stores it in your database with its attribution, and later reads come from your catalogue.

## Installation

1. Add `https://github.com/giannello/opennutrition-ha` as an app repository.
2. Install the third-party **Postgres 17** app from `https://github.com/alexbelgium/hassio-addons`.
3. In Postgres, set `POSTGRES_DB=opennutrition`, `POSTGRES_USER=opennutrition`, and a
   `POSTGRES_PASSWORD` **before its first start**. The official image only creates the database
   and user when its data directory is empty.
4. Optionally clear the published `5432/tcp` port so Postgres is reachable only by other apps.
5. Install **OpenNutrition**, set `db_password` to the same password, and check `db_host`,
   `db_name`, and `db_user`.
6. Set `app_url` to the full origin users see in the browser.
7. Start the app and open it from the sidebar. The first account becomes the admin.

The default `db_host` is `db21ed7f-postgres-latest`, the internal hostname of alexbelgium's
Postgres 17 add-on. If you use another Postgres app, enter its hostname instead.

## Configuration

| Option | Type | Required | Default | Description |
|---|---|---|---|---|
| `db_host` | str | Yes | `db21ed7f-postgres-latest` | Internal hostname of the Postgres app |
| `db_port` | port | Yes | `5432` | Postgres port |
| `db_name` | str | Yes | `opennutrition` | Database name |
| `db_user` | str | Yes | `opennutrition` | Database user |
| `db_password` | password | Yes | none | Password for the database user |
| `db_ssl` | str | No | `disable` | `disable` or `require` |
| `app_url` | url | Yes | `http://homeassistant.local:8123` | Full origin users see in the browser |
| `rp_id` | str | No | empty | Bare passkey hostname; derived from `app_url` when empty |
| `registration_open` | bool | No | `true` | Allow new accounts; `false` makes the app invite-only |
| `login_required` | bool | No | `true` | Require sign-in; only turn off on a private network |
| `session_days` | int | No | `30` | Session lifetime in days |
| `off_enabled` | bool | No | `true` | Fetch products from Open Food Facts |
| `off_user_agent` | str | Yes | placeholder | Contact string sent to Open Food Facts |
| `max_upload_mb` | int | No | `10` | Largest meal photo, 1–50 MB |
| `ssl` | bool | No | `false` | Terminate TLS in nginx for the direct port |
| `certfile` | str | No | `fullchain.pem` | Certificate in the Home Assistant SSL folder |
| `keyfile` | str | No | `privkey.pem` | Private key in the Home Assistant SSL folder |

`app_url` must include the scheme and, when non-standard, the port. It is used for passkeys and
for deciding whether cookies are `Secure`. If `rp_id` is empty, the app derives it from the host
in `app_url`. Keep `login_required` on unless only you can reach the app.

Set a real contact in `off_user_agent`, for example `openNutrition HA (you@example.com)`. Open
Food Facts asks for a descriptive user agent and enforces 100 product reads and 10 searches per
minute. Lookups need internet access.

## Food data

Open Food Facts covers packaged, barcoded products. It does not provide a complete catalogue of
generic foods such as loose fruit, vegetables, or unbranded ingredients. This app deliberately
ships no bundled foods and no importer, so those foods will not appear until a user adds them
from the app itself. There is no live USDA or NIH supplement search in this image.

Open Food Facts data is licensed ODbL 1.0 and images are CC BY-SA 3.0. The app stores provider,
record ID, attribution, source URL, and image licence with each product it keeps.

## Database and migrations

The app waits up to two minutes for Postgres at startup, then applies pending Drizzle migrations
automatically (`AUTO_MIGRATE=true`). The connection string is built from the options above; the
password is URL-encoded, so generated passwords containing `@`, `/`, `?`, `#`, or `%` work.

If the connection fails, the app log names the failing option group. Postgres must be running
before OpenNutrition starts.

## Ingress

The app appears in the Home Assistant sidebar. nginx proxies requests to the upstream server on
`127.0.0.1:3000`. Ingress needs no published port and is restricted to the Supervisor.

nginx removes the upstream `X-Frame-Options: DENY` header and sends `SAMEORIGIN`, so the app can be
embedded in Home Assistant. It also forwards the browser `Host` and `X-Forwarded-*` headers.

## Direct access (port 3006)

Enable `3006/tcp` in the app **Network** settings to expose the web UI to clients outside Home
Assistant ingress, such as a phone camera or a reverse proxy.

- With `ssl: false` (default), nginx serves plain HTTP on 3006. Put it behind TLS before exposing
  it to the internet.
- With `ssl: true`, nginx terminates TLS using `certfile` and `keyfile` from the Home Assistant
  SSL folder. If either file is missing, the direct listener is not started and the log says why.

The direct port overwrites `X-Forwarded-For` with the peer address, so clients cannot spoof their
address through a forwarded header. Passkeys are bound to `app_url`; if you use both ingress and
direct access, they will work only on the origin configured there.

Passkeys (WebAuthn) require HTTPS, or `localhost`. Password sign-in remains available.

## Data and backups

The diary, accounts, sessions, passkey credentials, and cached food products live in the external
Postgres app. This app's `/data` folder holds only:

| Path | Contents |
|---|---|
| `/data/uploads/` | Kept meal photos |
| `/data/options.json` | App options managed by the Supervisor |

`/data` survives restarts, updates, and reboots. **Uninstalling the app deletes it.** Create a
backup first.

A **full** Home Assistant backup includes both Postgres and OpenNutrition. For a **partial**
backup, select both apps. The Postgres add-on uses a cold backup, so the Supervisor stops it
while taking the snapshot. Restore Postgres first, then OpenNutrition.

Kept meal photos are written as complete files, so Home Assistant can back up this app's `/data`
while it keeps running.

## Security

The app does not use privileged mode, host networking, or the Docker socket. Only the Home
Assistant SSL folder is mapped, read-only. No custom AppArmor profile is shipped; on Home
Assistant OS and Supervised installs the container uses Docker's default profile, like the
official apps.

## Versioning

The app version mirrors the upstream openNutrition release with a fourth component for the
packaging revision. `0.3.3.1` is upstream openNutrition 0.3.3, packaging revision 1. Increase the
fourth component (`0.3.3.2`, ...) for Home Assistant-only fixes; change the first three when
packaging a new upstream release.

## Support

Report packaging issues at
[github.com/giannello/opennutrition-ha/issues](https://github.com/giannello/opennutrition-ha/issues).
Report upstream openNutrition bugs at
[github.com/DuarteSantos8/openNutrition/issues](https://github.com/DuarteSantos8/openNutrition/issues).

## License

The packaging code is licensed under the
[GNU Affero General Public License v3.0 or later](https://github.com/giannello/opennutrition-ha/blob/main/LICENSE).
Upstream openNutrition is also AGPL-3.0-or-later. Open Food Facts data and images carry their own
licences as described above.
