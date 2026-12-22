# pi extensions and harness configuration

Everything installed in pi on the client machine and the repos behind
the stack ([pi-ollama](https://github.com/m0rtadelo/pi-ollama),
[subagent](https://github.com/m0rtadelo/subagent)).

## pi configuration (`~/.pi/agent/`)

`settings.json`:

- `defaultProvider: "ollama"`, `defaultModel: "qwen4-35b-a3b_512k"`,
  `defaultThinkingLevel: "high"`
- npm packages: `pi-metrics` (token/cost telemetry),
  `@narumitw/pi-caffeinate`, `pi-web-access`, `@juicesharp/rpiv-todo`

`pi-ollama.json` (pi-ollama extension config):

```json
{
  "baseUrl": "http://<server>:9999",
  "apiKey": "ollama",
  "api": "openai-completions",
  "compat": { "supportsDeveloperRole": false, "supportsReasoningEffort": false },
  "authHeader": false,
  "prefix": "/v1"
}
```

In other words: pi speaks **OpenAI** (`/v1/...`) against the custom proxy, with
no real auth. `compat.supportsReasoningEffort` stays `false` in the base
config, but the extension **enables it dynamically per model** when
`/api/show` declares `thinking_control: "chat-template"` (see below).

## Installed extensions (`~/.pi/agent/extensions/`)

| Extension | Origin | What it does |
|---|---|---|
| [`pi-ollama`](https://github.com/m0rtadelo/pi-ollama) | own fork (see below) | Discovers models and registers the `ollama` provider |
| `subagent` | custom | `subagent` tool for delegating tasks |
| `pi-blender-bridge` | external | Blender bridge |
| `pi-extensions-i18n` | external | Extension i18n (`config.json` only) |

## pi-ollama — fork [`m0rtadelo/pi-ollama`](https://github.com/m0rtadelo/pi-ollama)

- **Upstream**: `jamesjfoong/pi-ollama` (npm `@jamesjfoong/pi-ollama`):
  Ollama model auto-discovery for pi.
- **Fork goal**: make the extension work against the **custom `llm` proxy**
  (which is not real Ollama) by exploiting the Ollama-standard metadata the
  proxy synthesizes in `/api/show`.
- The installed copy (`~/.pi/agent/extensions/pi-ollama`) is a clone of the
  repo's `extensions/` folder.

### Fork commits on top of `upstream/main` (the original three; the repo has since moved on with releases and docs)

| Commit | Content |
|---|---|
| `ef27a86` feat: consume Ollama-standard model metadata from /api/show | `discovery.ts` +50: parses `num_predict` from the Modelfile string → `maxTokens`; maps `thinking:{values}` (validated against pi's 7 levels: off/minimal/low/medium/high/xhigh/max) to `thinkingLevelMap`; `thinking_control:"chat-template"` sets `compat.supportsReasoningEffort=true` so pi sends standard `reasoning_effort` and the server translates it. +59 lines of tests |
| `48f7898` fix: await live discovery in the extension factory | The factory awaits live discovery: pi keeps the process alive long enough to register the provider in non-interactive modes (`-p`, `--list-models`). The cache is still registered first so startup is never blocked |
| `80d5be2` chore: repoint repo metadata to m0rtadelo fork | package.json/README point to the fork |

### Startup and discovery flow

```mermaid
flowchart TD
  A["pi starts the extension"] --> B["resolveConfig()<br/>(pi-ollama.json)"]
  B --> C["load local cache<br/>(cache.ts)"]
  C --> D["registerProvider(pi, cache)<br/>— startup never blocked"]
  D --> E["live discovery (awaited):<br/>GET /v1/models<br/>(fallback: GET /api/tags)"]
  E -- success --> F["for each model:<br/>POST /api/show"]
  E -- error --> G["fall back to cache<br/>(stale OK)"]
  F --> H{"standard metadata?"}
  H -- "thinking.values" --> I["limit pi levels<br/>off/low/high/xhigh…"]
  H -- "num_predict" --> J["model's maxTokens"]
  H -- "thinking_control:<br/>chat-template" --> K["compat.supportsReasoningEffort=true<br/>→ pi sends standard reasoning_effort"]
  I & J & K --> L["'ollama' provider updated<br/>+ cache persisted"]
```

Modules: `index.ts` (factory), `discovery.ts` (HTTP + metadata), `provider.ts`
(registration), `config.ts` + `setup-wizard.ts` (TUI wizard with endpoint
presets), `overrides.ts` (vision/thinking/ctx patches via `/ollama-fix`),
`commands.ts` (`/ollama-info`, `/ollama-fix`, …), `cache.ts`.

## subagent — [m0rtadelo/subagent](https://github.com/m0rtadelo/subagent)

- Adds the `subagent` tool: each agent runs in a **fresh `pi` subprocess**
  with an isolated context (`--no-session`), multiple parallel calls, and
  markdown definitions with frontmatter (`name`, `tools`, `model`,
  `thinking`, `timeout`).
- Installed at `~/.pi/agent/extensions/subagent` (clone of the repo above):
  live status on the tool card, transcripts, run viewer, per-run metadata in
  `~/.pi/agent/subagent-runs/`, per-session pruning, timeouts with
  SIGTERM→SIGKILL.
- Agents in `~/.pi/agent/agents/`: **builder**, **explorer** (web research to
  save parent context), **reviewer**.

```mermaid
sequenceDiagram
  participant main as pi session (main)
  participant tool as subagent tool
  participant child as pi --no-session subprocess
  participant runs as ~/.pi/agent/subagent-runs/

  main->>tool: subagent {agent:"explorer", task, model?, thinking?, timeout?}
  tool->>tool: resolve agent (~/.pi/agent/agents/*.md<br/>or .pi/agents/) · priority: tool-call › frontmatter › settings
  tool->>child: spawn pi with system prompt = body of the .md
  child->>runs: writes meta + transcript (live status)
  Note over main,child: N calls in one message run in parallel, and the child sees the same extensions (it can delegate to another subagent)
  child-->>tool: final result (or timeout: SIGTERM, SIGKILL after 5 s)
  tool-->>main: subagent's final text
```

## Full flow of a pi session

```mermaid
flowchart LR
  subgraph boot["startup"]
    pi["pi (client)"] --> disc["pi-ollama:<br/>cache + discovery<br/>/v1/models · /api/show"]
  end
  subgraph run["session"]
    pi --> sel["/model → qwen4-35b-a3b_512k<br/>thinking high"]
    sel --> api["/v1/chat/completions<br/>→ proxy <server>:9999"]
    api --> motor["engine on the server GPU<br/>(swap + idle timeout)"]
    pi -.delegation.-> sub["subagent:<br/>builder · explorer · reviewer"]
    sub -.same catalog.-> api
  end
```