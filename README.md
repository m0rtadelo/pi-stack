# pi-stack

m0rtadelo's local AI stack: **pi.dev** + the **pi-ollama** extension + the
**llm** inference proxy — documented, versioned, and installable with one
command.

📖 **Full docs: [m0rtadelo.github.io/pi-stack](https://m0rtadelo.github.io/pi-stack/)**

## What's in the stack

| Piece | What it is | Where it lives |
|---|---|---|
| `pi-ollama` | pi extension: model discovery + `ollama` provider against the `llm` proxy (fork of `jamesjfoong/pi-ollama`) | [m0rtadelo/pi-ollama](https://github.com/m0rtadelo/pi-ollama) |
| `subagent` | pi extension: `subagent` tool for delegating tasks to fresh pi subprocesses | [m0rtadelo/subagent](https://github.com/m0rtadelo/subagent) |
| `llm` | the inference proxy (server side): one URL speaking Ollama + OpenAI, multi-engine (llama.cpp / Basalt / Strata) | [m0rtadelo/llm](https://github.com/m0rtadelo/llm) |
| Skills | `/dev` (spec-driven-dev), git-branching, english-comments, js-doc | this repo: `stack/skills/` |
| Agents | builder, explorer, reviewer | this repo: `stack/agents/` |
| Config templates | `pi-ollama.json`, `settings.json` | this repo: `stack/config/` |

## Quick start (client)

```bash
git clone https://github.com/m0rtadelo/pi-stack.git
cd pi-stack
./install.sh
```

Then edit `~/.pi/agent/pi-ollama.json` (set `baseUrl` to your `llm` server)
and open `pi`. Full instructions: [docs/install.md](docs/install.md).

## Repository layout

```
docs/                  the MkDocs Material site source (published on Pages)
stack/skills/          skills shipped with the stack (/dev, git-branching, …)
stack/agents/          agent definitions (builder, explorer, reviewer)
stack/config/          config templates (pi-ollama.json, settings.json)
install.sh             client installer (extensions, skills, agents, config)
```

The server side (`llm`) is a separate repo with its own installers; see
[docs/llm-service.md](docs/llm-service.md).