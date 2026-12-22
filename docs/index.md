# My local AI system (pi.dev + llm inference hub)

Documentation of m0rtadelo's local AI system: how the [pi.dev](https://pi.dev)
harness, its extensions, and the custom inference service
[`llm`](https://github.com/m0rtadelo/llm) fit together. The `llm` service is not just a multi-engine
proxy: it is the **centralized hub for models and configuration**. It exposes
the GGUF/Basalt/Strata models hosted on the server and, through
Ollama-standard metadata (`/api/show`), it is the single source of truth for
every model's capabilities — context length, thinking levels, max output
tokens, vision — so no client ever needs per-model configuration.

The architecture is deployment-agnostic: the client (pi) and the server
(`llm`) can live on the same machine or on different ones, on any OS
combination. The diagrams below use the generic roles **Client** and
**Server**.

## Architecture

```mermaid
flowchart TB
  subgraph client["Client machine"]
    pi["pi harness<br/>provider: ollama · model: <default model> · thinking level"]
    ext_ollama["pi-ollama extension<br/>(m0rtadelo/pi-ollama fork)"]
    ext_sub["subagent extension<br/>(custom)"]
    ext_npm["npm packages:<br/>pi-metrics · pi-caffeinate<br/>pi-web-access · rpiv-todo"]
    agents["agents (~/.pi/agent/agents):<br/>builder · explorer · reviewer"]
    pi --> ext_ollama
    pi --> ext_sub
    pi --> ext_npm
    ext_sub -.spawns subprocess.-> agents
  end

  subgraph server["Server machine (GPU)"]
    proxy["llm.py — proxy :9999<br/>Ollama + OpenAI APIs · web /config · /monitor"]
    e_llama["llama.cpp<br/>(several builds: default + custom)"]
    e_basalt["Basalt<br/>(.basalt NVFP4 packs)"]
    e_strata["Strata<br/>(per-context configs, draft-MTP / loop)"]
    disk[("model storage<br/>GGUF · .basalt packs")]
    proxy --> e_llama
    proxy --> e_basalt
    proxy --> e_strata
    e_llama --> disk
    e_basalt --> disk
    e_strata --> disk
  end

  pi -- "HTTP: /v1/chat/completions · /v1/models<br/>(discovery: /api/tags · /api/show)" --> proxy
```

Key points:

- **Client**: runs pi. The [pi-ollama](https://github.com/m0rtadelo/pi-ollama)
  extension talks to the server via the OpenAI API (`/v1/...`) and enriches
  metadata with `/api/show`.
- **Server**: runs the `llm.py` proxy and the inference engines; it listens
  on a configurable port (default example: `9999`) and can be bound to
  `localhost` (same-machine deployment) or to the network (LAN deployment).
- **Single active engine**: requesting another model triggers an automatic
  swap (kills the previous process tree) and the idle timeout frees VRAM after
  inactivity.
- **Centralized model configuration (zero per-client setup)**: every model's
  capabilities are declared once in the server's `models.json` and exposed via
  Ollama-standard metadata. The pi-ollama extension discovers them all
  automatically — thinking levels, `maxTokens`, vision, context — so there is
  no need to configure thinking mode, tokens or vision per model in pi (or in
  any other client). Every client pointing at the server inherits the same
  server-defined configuration.
- **Thinking contract**: each model declares its reasoning levels in
  `models.json`; the proxy exposes them with Ollama-standard metadata and
  translates pi's standard `reasoning_effort` to the engine's format (details
  in [llm-service.md](llm-service.md#thinking-control-the-contract-with-pi)).

## Documents

| File | Content |
|---|---|
| [install.md](install.md) | Install the whole stack on a new machine (client + server) |
| [llm-service.md](llm-service.md) | The [`llm`](https://github.com/m0rtadelo/llm) project: internal architecture, engine lifecycle, endpoints, thinking control, commit-history evolution |
| [models.md](models.md) | Model and engine catalog + a request's end-to-end flow |
| [pi-extensions.md](pi-extensions.md) | pi extensions: [pi-ollama](https://github.com/m0rtadelo/pi-ollama) (fork), subagent, pi configuration, and commit-history evolution |
| [snapshots/live-config-2026-12-19.json](snapshots/live-config-2026-12-19.json) | Dated copy of the service's live configuration |

## System quick start

1. On the server machine, start the service.
   Check: `curl http://<server>:9999/api/version` → `{"version":"0.1.0"}`.
2. On the client machine, open `pi`. The **pi-ollama** extension registers the
   catalog from cache instantly and discovers models live (`/v1/models` +
   `/api/show`); the default model is whatever the server declares as such.
3. The first request to a model loads the engine (packs can be large; this can
   take several minutes).

## Repositories

| Repo | Role |
|---|---|
| [m0rtadelo/pi-stack](https://github.com/m0rtadelo/pi-stack) | this repo: docs, skills, agents, config templates, installer |
| [m0rtadelo/pi-ollama](https://github.com/m0rtadelo/pi-ollama) | pi extension: model discovery + `ollama` provider against the `llm` proxy (fork of `jamesjfoong/pi-ollama`) |
| [m0rtadelo/subagent](https://github.com/m0rtadelo/subagent) | pi extension: `subagent` tool for delegating tasks to fresh pi subprocesses |
| [m0rtadelo/llm](https://github.com/m0rtadelo/llm) | the `llm` inference proxy (server side) |