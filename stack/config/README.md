# Config templates

Templates for the stack's pi configuration. `install.sh` copies them only
when the destination does not exist yet (never overwrites):

| Template | Destination | Notes |
|---|---|---|
| `pi-ollama.json` | `~/.pi/agent/pi-ollama.json` | Set `baseUrl` to your `llm` server (e.g. `http://192.168.1.10:9999`). |
| `settings.template.json` | `~/.pi/agent/settings.json` | Recommended defaults: ollama provider + npm packages. Merge manually into an existing `settings.json`. |

Note: the example `defaultModel` (`qwen4-35b-a3b_512k`) is only an example —
the model catalog comes from the server (`/v1/models` + `/api/show`), so pick
whatever your server declares.