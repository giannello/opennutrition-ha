// Minimal Supervisor API stand-in for the CI smoke test.
//
// Modern bashio reads app options from the Supervisor over HTTP instead of
// /data/options.json. Outside Home Assistant that endpoint does not exist, so
// the app stops because it cannot read its options. Answer every request with
// the same options payload; the app only needs /addons/self/options/config.
const http = require("http");

const data = {
  db_host: "opennutrition-postgres",
  db_port: 5432,
  db_name: "opennutrition",
  db_user: "opennutrition",
  db_password: "smoke-pass",
  db_ssl: "disable",
  app_url: "http://localhost:8123",
  rp_id: "localhost",
  registration_open: true,
  login_required: true,
  session_days: 30,
  off_enabled: true,
  off_user_agent: "opennutrition-addon-smoke-test",
  max_upload_mb: 10,
  ssl: false,
  certfile: "fullchain.pem",
  keyfile: "privkey.pem",
};

const body = JSON.stringify({ result: "ok", data });

http
  .createServer((request, response) => {
    response.writeHead(200, {
      "Content-Type": "application/json",
      "Content-Length": Buffer.byteLength(body),
    });
    response.end(body);
  })
  .listen(80, "127.0.0.1");
