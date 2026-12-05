# Farm Agent - Documentation

The agent connects **out** to Farm (`wss://<farm>/agent/connect`) and calls the BamBuddy REST API
with an API key. Farm never reaches into your network, and BamBuddy's key and Connected App secret
stay in this app's configuration.

## Configuration Options

| Option | Type | Default | Required |
|--------|------|---------|----------|
| `farm_url` | `url` | `https://farm.bbox.kiev.ua` | yes |
| `agent_token` | `password` | - | yes |
| `bambuddy_url` | `url` | `http://172.30.32.1:8000` | yes |
| `bambuddy_api_key` | `password` | - | yes |
| `bambuddy_connect_client_id` | `str` | - | for sign-in |
| `bambuddy_connect_client_secret` | `password` | - | for sign-in |
| `log_level` | `debug`, `info`, `warn`, `error` | `info` | - |

### `agent_token`

A long random value (`openssl rand -base64 48`). Set the **same** value as the Farm Worker secret
`AGENT_TOKEN` (`wrangler secret put AGENT_TOKEN`).

### `bambuddy_url`

The BamBuddy app uses the host network on port 8000; this app runs on the Supervisor network, whose
gateway `172.30.32.1` is the host. If that does not work on your installation, use the host's LAN
address, e.g. `http://<ha-host>:8000`.

### `bambuddy_api_key`

Create it in BamBuddy: **Settings -> API keys**. Enable only **Queue**, **Read status**, **Manage
library** and **Send notifications**. Keep **Control printer**, **Manage inventory** and **Cloud
access** off - the agent never needs them.

### `bambuddy_connect_client_id` / `bambuddy_connect_client_secret`

For "Sign in with BamBuddy" in Farm. In BamBuddy: **Settings -> API keys -> Connected apps -> Add**,
name `Farm`, callback URL `https://<farm>/auth/callback`. Copy the client ID and the secret (shown
once). Farm's Worker gets the client ID too (`BAMBUDDY_CONNECT_CLIENT_ID`); the secret stays here.

## Updates

Each `agent-v<version>` release of Farm publishes a new agent image; this repository's auto-update
builds the app for it and Home Assistant offers the update.

## Logs

JSON lines. Secrets are never printed: the start line shows only whether each one is set.
