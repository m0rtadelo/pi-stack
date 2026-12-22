# The `llm` service — custom inference proxy

Repository: [github.com/m0rtadelo/llm](https://github.com/m0rtadelo/llm).

## Project goal

Replace a full Ollama installation with a **single-file proxy**
(`llm.py`, ~80 KB, sole dependency `aiohttp`) that:

1. Exposes **a single URL** compatible with **both Ollama** (`/api/*`) **and
   OpenAI** (`/v1/*`) so any client (pi.dev, opencode, ollamaChat, editors) can
   pin an interchangeable local backend.
2. **Manages heterogeneous inference engines** (llama.cpp with several builds,
   Basalt, Strata) as subprocesses: spawn them on demand, swap between models,
   and unload them on inactivity so VRAM isn't wasted.
3. Provides **Ollama-standard metadata** (`/api/show`) so extensions can
   discover capabilities (context, vision, thinking levels) without
   hardcoding.

## Internal architecture

```mermaid
flowchart TB
  client["Clients<br/>(pi-ollama, opencode, ollamaChat…)"] --> app["aiohttp app (create_app)<br/>CORS middleware · error middleware"]

  app --> routes_api["Ollama API<br/>/api/chat · /api/generate<br/>/api/tags · /api/show · /api/version"]
  app --> routes_oai["OpenAI API<br/>/v1/chat/completions · /v1/models"]
  app --> routes_web["Web<br/>/config (+/api/config)<br/>/monitor (+ reverse proxy)<br/>/_monitor/info"]

  routes_api -- "Ollama⇄OpenAI translation<br/>ollama_chat_body_to_openai()<br/>openai_chunk_to_ollama()" --> core
  routes_oai --> core["Server"]
  core --> mp["ModelProcess<br/>(single active engine)"]

  mp -- "spawn on a free port<br/>llamacpp / basalt / strata" --> engine1["active engine<br/>127.0.0.1:&lt;random&gt;"]
  routes_web -- "/monitor (reverse proxy,<br/>SSE, read-only)" --> engine1
  cfg[("~/.config/llm/<br/>config.json · models.json")] --> core
  webui["Web editor /config"] -- "POST /api/config<br/>validates, persists atomically,<br/>stops the engine" --> cfg
```

Main sections of `llm.py`:

| Section | Responsibility |
|---|---|
| `THINKING_CONTROL_MODES`, `_normalize_thinking_control()` | `reasoning_effort` → `chat_template_kwargs` translation |
| `_validate_model_metadata()`, `load_config()`, `_persist_editable_config()` | validation and atomic persistence of `models.json`/`engines` |
| `ollama_chat_body_to_openai()`, `openai_chunk_to_ollama()` and `_generate` variants | dual API translation and streaming |
| `class ModelProcess` | engine lifecycle (spawn, swap, idle, monitor, `kill_processes`) |
| `class Server` + `create_app()` | HTTP handlers, CORS/error middleware, routes |

## Engine lifecycle (ModelProcess)

```mermaid
stateDiagram-v2
  [*] --> Stopped
  Stopped --> Loading: first request for model X<br/>(global lock)
  Loading --> Loading: kill_processes (e.g. steam)<br/>+ spawn the engine on a free port
  Loading --> Ready: health check OK<br/>(load_timeout, generous by default)
  Loading --> Stopped: failure or timeout
  Ready --> Ready: request to the same model<br/>(resets idle timer)
  Ready --> Loading: request to a different model Y<br/>(kills the previous process tree)
  Ready --> Unloading: idle_timeout exceeded<br/>(600 s by default)
  Unloading --> Stopped
```

- `ensure_model()` takes an `asyncio.Lock` to serialize spawns/switches.
- `monitor_target()` is read **without the lock** so `/monitor` doesn't get
  blocked during a load; the fallback page auto-reloads via `/_monitor/info`
  (status: `engine`, `model`, `ready`, `generation`).
- The swap kills the whole tree (`taskkill /F /T` on Windows, group kill on
  macOS), because Basalt starts a Python server + child engine.
- `monitor_keepalive` lets a monitor tab count as activity and avoid the
  unload.

## Thinking control (the contract with pi)

Full chain, from `models.json` to the engine:

```mermaid
sequenceDiagram
  participant json as "models.json (server)"
  participant proxy as "llm.py :9999"
  participant ext as "pi-ollama (client)"
  participant pi as "pi session"

  json->>proxy: "thinking: {values:[off,low,high,xhigh], default:low}<br/>thinking_control: chat-template · max_tokens · capabilities"
  ext->>proxy: POST /api/show {name}
  proxy-->>ext: model_info (ctx) + parameters (num_predict) + thinking + thinking_control
  ext->>pi: register model: thinking levels limited,<br/>maxTokens, compat.supportsReasoningEffort=true
  pi->>proxy: POST /v1/chat/completions {reasoning_effort: "high"}
  proxy->>proxy: _normalize_thinking_control()<br/>→ chat_template_kwargs {enable_thinking:true, reasoning_effort:"high"}
  proxy->>proxy: forward to the engine (Strata/Basalt/llama-server)
  proxy-->>pi: SSE stream with reasoning_content + content + usage
```

`_normalize_thinking_control()` rules:

- `thinking_control` absent → pass-through: `reasoning_effort` is sent as-is.
- `thinking_control: "chat-template"` → the proxy synthesizes
  `chat_template_kwargs: {enable_thinking, reasoning_effort}` (levels
  off/false/none/etc. disable thinking; the rest pass through as level names).

## Endpoints (live-verified on 2026-12-19)

| Endpoint | Function |
|---|---|
| `GET /api/version` | `{"version":"0.1.0"}` ✔ |
| `GET /api/tags` | `{models:[{name,size?}]}` list ✔ |
| `GET /v1/models` | Same, OpenAI format ✔ |
| `POST /api/chat`, `/api/generate` | Ollama with NDJSON streaming; `think`, `chat_template_kwargs` and `options` forwarded |
| `POST /v1/chat/completions` | OpenAI ✔ (tested: `reasoning_content`, usage and engine `timings`) |
| `POST /api/show` | ctx (`llama.context_length` ← `context_length`/`params`), `capabilities`, `num_predict <max_tokens>`, `thinking` object, `thinking_control` |
| `GET /` | 302 → `/monitor` |
| `GET /monitor`, `/monitor/{tail}` | Engine reverse proxy (Basalt/Strata UI; custom fallback for llama.cpp) |
| `GET /_monitor/info` | Internal status JSON |
| `GET /config`, `GET/POST /api/config` | Web editor; apply validates, saves atomically and stops the engine |

## Production configuration

The service reads its configuration from `~/.config/llm/` (`config.json` +
`models.json`; on Windows: `%USERPROFILE%\.config\llm\`). Relevant keys:

- `config.json`: `port` (9999 in production), `host` `0.0.0.0`, `idle_timeout`,
  `load_timeout`, `llama_log_level`, `max_body_size` (base64 images inflate
  the body ~4/3), `kill_processes` (default `["steam"]`), `monitor_*` and the
  `engines` map (see [models.md](models.md)).
- `models.json`: per model `name`, `path`, `params` (engine flags),
  `engine`, `context_length`, `capabilities`, `thinking`, `max_tokens`,
  `thinking_control`.

Engine types by `type`:

| `type` | Command |
|---|---|
| `llamacpp` (default) | `<server> [params] -m <path> --host 127.0.0.1 --port <random> [model params]` |
| `basalt` | `<server> serve [params] --model <pack> --alias <name> --host 127.0.0.1 --port <random> [model params]` |
| `strata` | `<server> serve [params] --host 127.0.0.1 --port <random>` — `params` must include `--profile` or `--config` |

## Launchers and deployment

The repo ships launchers for each platform (paths are examples — adapt them
to your own layout):

- **Windows**: `llm.bat` → runs `llm.py` from the config directory.
- **macOS/Linux**: the `llm` shell script (activates `.venv` and runs
  `~/.config/llm/llm.py`), plus `llm_tray.py` (rumps menu-bar app) and the
  `llm.app` / `llm_service.app` bundles.
- **Any OS**: `python llm.py serve` works directly; the server can run on the
  same machine as the client (bind to `127.0.0.1`) or on a separate one.

## Project history (commits)

The log shows the evolution of the goal: from "simple llama.cpp proxy" to
"multi-engine manager with UI and reasoning control":

| Phase | Commits | What was added |
|---|---|---|
| Jul 2026 — base | `f5a295b` → `2a33360` | First commit, config/launchers, macOS menu app, README/AGENTS.md |
| Sep 2026 — resilience | `f82e9b6` | Auto-recovery from network errors |
| Oct 2026 — llama.cpp tuning | `b95e2ec`, `e7580bc` | `llama-params`, `load_timeout`, `llama_log_level` |
| Nov 2026 — multi-engine | `fce9e62`, `ad7fe02`, `87af77b` | **Named engines**, **Basalt** engine, **Strata** engine, `max_body_size` |
| Dec 2026 — capabilities | `47dfbfc` | `capabilities` in models.json (thinking/vision) |
| Dec 2026 — observability | `ae8d115`, `9cdb1e6`, `e262922` | `/monitor` (reverse proxy), `kill_processes`, fallback tests |
| Dec 2026 — remote UX | `f6dc160`, `abbc08a` | Web editor `/config` + `/api/config` |
| Dec 2026 — thinking | `8303ab3`, `113639c` | Thinking modes (Ollama-standard metadata) and `thinking_control` (`reasoning_effort` translation) — the final hook-up with [pi-ollama](https://github.com/m0rtadelo/pi-ollama) |

## Tests

`tests/` (pytest, `.venv` environment): `test_api_translation` (dual
Ollama⇄OpenAI translation), `test_request_mapping`, `test_model_metadata`,
`test_config_ui`, `test_engine_launch`, `test_monitor` (includes the fallback
page). Coverage aligned with the history's phases: every major feature arrived
with its tests.