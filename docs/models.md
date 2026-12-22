# Model and engine catalog (live-verified)

Source: `GET http://<server>:9999/api/config` and `/v1/models`, queried on
**2026-12-19**. Full snapshot in
[snapshots/live-config-2026-12-19.json](snapshots/live-config-2026-12-19.json).

All paths are examples from the server machine's model disk (e.g. `D:\models`
on Windows); adapt them to your own layout.

## Defined engines (config.json → engines)

| Name | Type | Binary / config |
|---|---|---|
| `llama-opensense` | llamacpp | `C:\Root\llm\llama-opensense\build\bin\llama-server.exe` |
| `llama-bonsai` | llamacpp | `C:\Root\llm\llama-bonsai\llama-server.exe` (build with Bonsai/Ternary + MTP support) |
| `llama-inkling` | llamacpp | `C:\Root\llm\llama.cpp-inkling\llama-server.exe` (Inkling build) |
| `basalt` | basalt | `C:\Root\llm\basalt-v0.8.0-windows-x64\bin\basalt.exe` |
| `strata-128k`, `strata-128k-loop`, `strata-192k`, `strata-192k-loop` | strata | `C:\Root\llm\strata-control-0.1.80\bin\strata.cmd` + `--config D:\models\qwen4-strata-gguf\install\strata-qwen4-35b-a3b-ud-q4_k_xl.int8-q8ple-<128k\|192k>-<draft-mtp\|loop>.json` |
| `strata-inkling2-uncensored-128k` | strata | `strata.cmd` + uncensored Inkling-2-Mini config |

Models without an `engine` field use the default engine (global `llama-server`).

## Catalog (17 models)

```mermaid
flowchart LR
  req["Request<br/>(model name)"] --> pick{"engine?"}
  pick -- "strata-*" --> st["strata serve --config &lt;profile&gt;<br/>(Qwen4-35B 128k/192k, Inkling2)"]
  pick -- "basalt" --> bs["basalt serve --model &lt;NVFP4 pack&gt;<br/>(Qwen4-35B 256k–512k, Inkling2 246k/364k)"]
  pick -- "llama-bonsai" --> bo["llama-server Bonsai build<br/>(qwen3.8-27b_246k)"]
  pick -- "default" --> lc["llama-server<br/>(Gemma-4, Qwen3.8-27B 36k–104k/VISION)"]
```

### Qwen4-35B-A3B (MoE ~35B/A3B, thinking+vision, default thinking `low`, levels off/low/high/xhigh)

| Model | Engine | Context | Pack |
|---|---|---|---|
| `qwen4-35b-a3b_128k` | strata-128k (draft-MTP) | 131,072 | `qwen4-strata-gguf` |
| `qwen4-35b-a3b_128k-loop` | strata-128k-loop | 131,072 | same, loop variant |
| `qwen4-35b-a3b_192k` | strata-192k (draft-MTP) | 196,608 | `qwen4-strata-gguf` |
| `qwen4-35b-a3b_192k-loop` | strata-192k-loop | 196,608 | same, loop variant |
| `qwen4-35b-a3b_512k` ★ | basalt | 512,000 | `Qwen4-35B-A3B-NVFP4.basalt` (~34 GB) |
| `qwen4-35b-a3b_Swift_512k` | basalt | 512,000 | `Swift-Qwen4-35B-A3B-NVFP4.basalt` |
| `qwen4-35b-a3b_abliterated_256k` | basalt | 256,000 | `Qwen4-35B-A3B-abliterated-NVFP4.basalt` |

★ = pi's `defaultModel`. Typical basalt parameters: `gpu 0`, `expert-cache
auto`, `kv int8`, `vision dynamic`, `max-running 1`, `fit-max-tokens`,
`vram-reserve-mib 300`, `max-context` = the profile's context.

### Qwen3.8-27B (GSQ-RCO IQ3_S + MTP, default thinking `low`)

| Model | Engine | Notes |
|---|---|---|
| `qwen3.8-27b_36k` / `_64k` / `_73k` / `_104k` | default | same GGUF `Qwen3.8-27B-GSQ-RCO-IQ3_S-mtp.gguf`, different `ctx-size` |
| `qwen3.8-27b_246k` | `llama-bonsai` | Bonsai build (`Ternary-Bonsai-2.5-27B-PTQ1_0-mtp.gguf`) |
| `qwen3.8-27b_VISION` | default | vision variant |

### Gemma-4 uncensored (default engine)

| Model | Pack |
|---|---|
| `gemma-4-e4b-uncensored` | `Gemma-4-E4B-Uncensored-HauhauCS-Aggressive-Q6_K_P.gguf` (~6.2 GB) |
| `gemma-4-26B-A4B-uncensored` | `gemma-4-26B-A4B-it-qat-heretic-UD-Q4_K_XL.gguf` (~14.2 GB) |

### Inkling-2-Mini (NVFP4 MX8)

| Model | Engine | Context | Capabilities |
|---|---|---|---|
| `inkling2-mini_246k` | basalt | 246,000 | thinking, vision |
| `inkling2-mini_364k` | basalt | 364,000 | thinking only |

Pack: `Inkling-2-Mini-NVFP4-MX8.basalt` (~19.6 GB). The engine
`strata-inkling2-uncensored-128k` is also already defined (uncensored version
via Strata).

## End-to-end flow of a request

```mermaid
sequenceDiagram
  autonumber
  participant pi as "pi (client)"
  participant proxy as "llm.py (server :9999)"
  participant eng as "engine (random port)"

  pi->>proxy: POST /v1/chat/completions {model, reasoning_effort}
  proxy->>proxy: ensure_model(): lock → kill_processes →<br/>active model? no → spawn the engine
  Note over proxy,eng: first time: loading the pack (12–34 GB),<br/>health-check until load_timeout
  proxy->>proxy: _normalize_thinking_control()<br/>reasoning_effort → chat_template_kwargs
  proxy->>eng: translated request (native OpenAI)
  eng-->>proxy: tokens (stream)
  proxy-->>pi: SSE (content + reasoning_content + usage + timings)
  Note over proxy: after idle_timeout (600 s) without activity<br/>the engine is unloaded and VRAM is freed
```

## Behavior verified on 2026-12-19

- `GET /api/version` → `{"version":"0.1.0"}` ✔
- `GET /v1/models` and `/api/tags` → all 17 models above ✔
- `POST /v1/chat/completions` with `qwen4-35b-a3b_512k` → response with
  `reasoning_content` + usage; decode ~84 tok/s and prompt ~176 tok/s ✔
- `GET /config` serves the web editor ✔; `/monitor` responds 302 ✔.
- The first request after inactivity loads the engine (expect a wait: the
  packs are large; `load_timeout` is generous).
- Only **one engine is active** at a time; switching models triggers a swap
  and the idle timeout frees VRAM.