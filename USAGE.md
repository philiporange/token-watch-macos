# Token Watch usage reference

Token Watch has three parts: a macOS menu bar app (`app/`), an iPhone companion app (`ios/`) and a Python FastAPI server (`server/`). The apps have no command-line interface; the server is started with one command. This file covers building, configuration, the HTTP APIs and what each part does.

## Quick start

Build and run the Mac app from source (macOS 14 or later, Swift 6.2 toolchain):

```bash
cd app
swift run
```

A menu bar item appears. Click it to open the popover with one card per provider whose credentials were found. The app runs as an accessory app: it has no Dock icon.

Run the server instead (Python 3.11 or newer):

```bash
cd server
python -m venv .venv
.venv/bin/pip install -r requirements.txt
.venv/bin/python -m aipace_server
```

The dashboard is then at `http://<server-address>:8036/` and the OpenAPI page at `/docs`.

## Building

### Mac app

| Command | Purpose |
|---------|---------|
| `cd app && swift run` | Build and run in debug mode. |
| `./scripts/build-dmg.sh` | Release build, wraps it in `dist/TokenWatch.app`, and produces `dist/TokenWatch-<version>.dmg`. |
| `./scripts/test.sh [swift test args]` | Runs `swift test` in `app/`, setting `DEVELOPER_DIR` to the default Xcode if unset. |

`build-dmg.sh` options:

| Option | Meaning |
|--------|---------|
| `--version X` | Stamp version X into Info.plist. Without it the existing `CFBundleShortVersionString` is used. |
| `--sign IDENTITY` | Codesign with a Developer ID identity (hardened runtime and timestamp), then verify. |
| `--notarize-profile P` | Notarize with a `notarytool` profile. Requires `--sign`; the script exits with an error otherwise. |
| `-h`, `--help` | Show the help text. |

Unknown options print the help and exit with status 1.

### iPhone app

Requires iOS 17 or later. The Xcode project is generated from `ios/project.yml`:

```bash
cd ios
xcodegen generate
ios-install iphone TokenWatchPhone.xcodeproj --scheme TokenWatchPhone --allow-provisioning-updates
```

`xcodegen` and `ios-install` are separate tools that are not part of this repository. Signing uses the development team named in `ios/project.yml`. The project also opens directly in Xcode. `cd ios && swift test` runs the `TokenWatchCore` library tests.

An optional file `ios/Resources/BootstrapConnection.plist` with `address` and `token` string entries pairs the app on first launch for personal builds. Leave it out of builds shared with anyone else.

## Providers and credentials

A provider appears once its local credentials are found.

| Provider | Where credentials come from |
|----------|-----------------------------|
| Claude | The `claude` login: `~/.claude/.credentials.json`, the Keychain, or the `CLAUDE_CODE_OAUTH_TOKEN` environment variable. |
| Codex | The `codex` login, read through `codex app-server`. |
| Gemini | Sign in with `agy`. Version 1.1.11 or later supplies grouped quotas through its `/usage` command; Keychain or token-file credentials allow direct polling. |
| z.ai | `ZAI_API_KEY` in the environment or in `~/.env`. |
| Muse | `muse login`: Keychain service `ai.meta.dev.credentials`, or `~/.config/muse/auth.json`. |
| AliCloud | The Model Studio console login in the Muon browser (the `login_aliyunid_ticket` cookie), or `ALICLOUD_CONSOLE_TICKET` in the environment or `~/.env`. A Token Plan API key alone cannot query usage. |
| Command Code | The `command-code` login in `~/.commandcode/auth.json`, or `COMMANDCODE_API_KEY`. |

macOS may ask you to approve a Keychain prompt; that is the app reading the existing CLI credentials. Several of the underlying quota endpoints are undocumented and may change.

## Mac app

### Menu bar and popover

- Left-click the status item to open the popover; right-click for the context menu.
- Each provider card shows its five-hour window, its weekly (or monthly) window and any model-specific windows, with countdowns to the next reset.
- The popover has an Open Settings button and a chart button that opens the Usage History window.
- The app refreshes on an interval and from the popover; the status item is rebuilt after sleep/wake and display changes.

### Options

| Section | Setting |
|---------|---------|
| General | Language; Launch at startup; Auto refresh interval (manual, 1, 2, 5, 10, 15 or 30 minutes). |
| Agents | Per-provider status and instructions, a toggle per provider to show only the weekly (or monthly) percentage in the menu bar, a toggle (off by default) to show Claude's Fable usage there instead of its weekly usage, and a toggle for showing Gemini's other models. |
| Banked resets | Apply banked resets automatically before they expire (off by default); minutes before expiry (stepper); reminder notifications (on by default). |
| Local API | Enable the API (off by default); port (default 8037); Share with iPhone; Copy pairing key; Regenerate key. |
| Menu bar reveals | Agents left unticked are hidden from the menu bar but shown temporarily when their pace is above or below set percentages (pace reveal), when weekly or monthly usage is below a percentage (reset reveal), or when the weekly or monthly reset is less than a set number of hours away (nearing-reset reveal). |

### Banked resets

Claude and Codex can grant reset credits that you redeem before they expire. They are listed on the provider's card with their expiry. **Apply** asks for confirmation and then redeems one; this cannot be undone and resets the provider's current usage windows. Some Claude offers can only be redeemed on claude.ai or Claude Desktop; those are listed with a note and Apply is disabled. Several resets of one kind show as one entry with a remaining count.

Automatic apply redeems a usable reset N minutes before it expires (default 5) while the app is open. It refreshes first to confirm the reset is still usable and reuses one idempotency key per reset, so a retry cannot spend a second credit. Enable automatic apply in only one place, the Mac app or the server.

Reminder notifications fire 24 hours, 12 hours, 4 hours, 1 hour and 15 minutes before a banked reset expires and are rescheduled after every reading.

### Usage history

Every tracked window is logged to a local SQLite database at `~/Library/Application Support/TokenWatch/usage-history.sqlite3`, kept indefinitely. A point is saved at most hourly, or sooner when usage moves by 1 percentage point; failed or rate-limited reads save nothing.

The Usage History window shows one chart per window over 24 hours, 7 days, 30 days, 90 days, a year or all time, with the 100 % limit and next reset marked. Two projections are drawn to the reset:

- Average pace: usage so far divided by elapsed window time.
- Trend: a least-squares fit over the last hour (five-hour windows), day (weekly and model windows) or three days (monthly windows).

## Local API (Mac app)

Off by default. When enabled it listens on `127.0.0.1` on the configured port (default 8037). Loopback requests need no key. With **Share with iPhone** on, the server also accepts LAN requests that send exactly one `Authorization: Bearer <pairing key>` header, and advertises itself over Bonjour as `_tokenwatch._tcp`. LAN traffic is plain HTTP.

| Method and path | Result |
|-----------------|--------|
| `GET /health` | `{"status": "ok"}`. |
| `GET /usage` | All providers keyed `claude`, `codex`, `gemini`, `zai`, `muse`, `alicloud`, `commandcode`, plus `last_updated` and `banked_reset_auto_apply`. |
| `GET /usage/<provider>` | One provider: `five_hour`, `weekly`, `model_windows`, `banked_resets`, `detail`, `pace_delta`, `updated_at`. |
| `POST /refresh` | Collects fresh readings from every provider, waits, and returns the `GET /usage` payload. Concurrent calls share the work. |
| `GET /resets` | Every banked reset (provider, `title`, `kind`, `granted_at`, `expires_at`, `status`, `usable`, `remaining`, `note`), soonest expiry first, plus the `auto_apply` setting. |
| `POST /resets/<provider>/<id>/apply` | Redeems one listed, usable reset and returns `outcome`, `applied`, `message` and refreshed `usage`. 404 if no longer listed, 409 if it cannot be applied now, 502 if the provider could not confirm. Confirm with the user before calling. |
| `GET /history?range=7d&provider=claude` | Logged series. `range` is `24h`, `7d` (default), `30d`, `90d`, `365d` or `all`; `provider` is optional. |

Each history series has `id` (for example `claude.weekly` or `claude.model:opus`), `label`, `kind`, `points` (`t`, `used`, `resets_at`), `current`, and `projections` (`average` and `trend`, each with `rate_per_hour`, `at_reset`, `limit_at` and the `from`/`to` points of the projected line). Unknown routes return a 404 error body listing the supported routes; wrong methods return 405.

Example:

```bash
curl http://127.0.0.1:8037/usage/claude
curl -X POST http://127.0.0.1:8037/refresh
curl -H "Authorization: Bearer $PAIRING_KEY" "http://<mac-address>:8037/history?range=30d"
```

## iPhone companion

A SwiftUI client for the Mac app's local API. It shows session and longer limits, reset times, model allowances, pacing and banked resets per provider. Tapping a provider opens its history charts and banked resets; applying a reset asks for confirmation and the Mac performs the redemption. The chart button shows the history of every provider from the Mac's log. Provider credentials stay on the Mac.

Pairing:

1. On the Mac, enable the Local API and **Share with iPhone**.
2. In the iPhone app, tap the cog, enter the Mac's address and port (host and port, with the default port 8037), and paste the key from **Copy pairing key**.
3. Keep the Mac app running and both devices on the same trusted network.

The app reads the Mac every minute while open and keeps its last reading offline. Pull down or tap refresh to request a fresh collection on the Mac. Failed reads retry after 5, 10, 20, then 30 seconds. Regenerating the key on the Mac disconnects paired clients until their key is updated.

The reset panel reads the public Codex Resets API and the Claude Resets feed directly over HTTPS, so it works away from the Mac. The bell enables notifications for new Codex announcements, a reminder 15 minutes before an expected reset, and newly reported Codex or Claude resets, plus the banked-reset expiry reminders scheduled locally from the last reading.

## Server

The FastAPI service in `server/` reads the same local credentials as the Mac app and caches the results. It is meant for hosts that are not Macs. It binds to `0.0.0.0:8036` by default and exposes account usage with no authentication, so restrict it to trusted networks.

### Configuration

Set in the environment or in a `.env` file (see `server/.env.example`).

| Variable | Default | Meaning |
|----------|---------|---------|
| `AIPACE_HOST` | `0.0.0.0` | Listen address. |
| `AIPACE_PORT` | `8036` | Listen port. |
| `AIPACE_REQUEST_TIMEOUT` | `20` | Provider HTTP timeout in seconds. |
| `AIPACE_CODEX_TIMEOUT` | `20` | Codex timeout in seconds. |
| `AIPACE_HISTORY_PATH` | `~/.local/share/aipace/usage-history.sqlite3` | SQLite history file; `~` is expanded and the directory is created on first use. |
| `AIPACE_REFRESH_MINUTES` | `5` | Periodic refresh interval; `0` disables it. |
| `AIPACE_AUTO_APPLY_RESETS` | off | `1`, `true`, `yes` or `on` applies usable resets before expiry. |
| `AIPACE_AUTO_APPLY_LEAD_MINUTES` | `5` | Minutes before expiry; clamped to 1-60. |
| `AGY_OAUTH_TOKEN_FILE` | unset | Overrides the Gemini token file; when set, quota is requested directly instead of through the `agy` CLI. |
| `ZAI_API_KEY` | unset | z.ai key, read from the environment or `~/.env`. |
| `ALICLOUD_CONSOLE_TICKET` | unset | AliCloud console ticket. |
| `COMMANDCODE_API_KEY` | unset | Command Code key. |

Dependencies are in `server/requirements.txt`: fastapi, httpx, peewee, python-dotenv, pytest and uvicorn.

### Endpoints

| Method and path | Result |
|-----------------|--------|
| `GET /health` | Liveness, with no provider calls. |
| `GET /usage` | All cached provider values plus `banked_reset_auto_apply`. |
| `GET /usage/claude`, `/codex`, `/gemini`, `/zai`, `/muse`, `/alicloud`, `/commandcode` | One cached provider. |
| `POST /refresh` | Fetches all providers concurrently and replaces the cache. |
| `GET /history?range=7d&provider=claude` | Stored history and projections without upstream calls. `range` accepts `24h`, `7d` (default), `30d`, `90d`, `365d`, `all`. Unknown providers return 404, invalid ranges 422. |
| `GET /resets` | All cached banked resets, soonest expiry first (no expiry last), plus `auto_apply` settings. |
| `POST /resets/{provider}/{reset_id}/apply` | Applies one usable Claude or Codex reset. Returns `provider`, `reset_id`, `outcome`, `applied`, `message`, `usage`. 200 for confirmed outcomes, 404 missing, 409 unusable, 502 upstream failure or uncertain outcome. Retries reuse the same in-memory idempotency key. |
| `GET /` | Web dashboard. |
| `GET /dashboard/history` | History charts and per-provider pace tables. |
| `GET /docs` | OpenAPI interface. |

Every provider payload includes `banked_resets` (empty for providers without them) and `cached_at`. A provider failure appears in that provider's window `message` fields and does not hide the others.

The cache fills at startup and refreshes every `AIPACE_REFRESH_MINUTES`. Auto-apply, when enabled, checks every 30 seconds, refreshes eligibility first, and waits at least 60 seconds before retrying an unsuccessful attempt.

### History rules

A sample is stored on the first reading, after at least 60 minutes since the last stored sample, or when usage changes by at least 1 percentage point from it (including drops). Null windows and failed readings change nothing. After a restart the current values fall back to the latest stored sample. The history response has `generated_at`, `range`, `since`, `rules` and ordered `series`; projections use all relevant stored samples regardless of the requested range, and dates are UTC ISO-8601 strings rounded to whole seconds.

### Tests

```bash
cd server
pytest
```

Mac app tests run with `./scripts/test.sh`, or for the API only `cd app && swift test --filter UsageAPIServerTests`.

## Troubleshooting

- Gemini without credentials shows "Gemini credentials not found. Run agy and sign in."
- A provider CLI that is missing reports "<name> is not installed or not on PATH."
- iPhone address errors: "Enter your Mac's address" (with an example host and port 8037) means the address field is empty or malformed; "The pairing key was not accepted" means the key must be copied again from the Mac; "This address did not return Token Watch usage" means the address or port is wrong; "Your Mac returned an error (N)" is a server error, so try again shortly.
- Requests from another device to the Mac app are rejected unless **Share with iPhone** is on and a single valid bearer key is sent.
- Local API 405 means the wrong HTTP method for the route; 404 lists the supported routes.
