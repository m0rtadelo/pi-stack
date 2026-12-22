# Install the stack

The stack has two sides:

- **Server** — the [`llm`](https://github.com/m0rtadelo/llm) inference proxy
  plus the models and engines (GPU machine).
- **Client** — pi with the `pi-ollama` and `subagent` extensions, the skills
  and agents of this repo.

## Requirements

- **Server**: a GPU machine, Python 3.10+ (`llm.py` only needs `aiohttp`),
  and the inference engines you want (llama.cpp builds, Basalt, Strata —
  optional, per model).
- **Client**: [pi](https://pi.dev) and `git`. Install pi with either:

  ```bash
  curl -fsSL https://pi.dev/install.sh | sh
  # or: npm install -g --ignore-scripts @earendil-works/pi-coding-agent
  ```

## Client — one command

```bash
git clone https://github.com/m0rtadelo/pi-stack.git
cd pi-stack
./install.sh
```

What it does (everything lands under `~/.pi/agent/`):

1. Clones (or fast-forward-updates) the extensions **pi-ollama** and
   **subagent** into `~/.pi/agent/extensions/`.
2. Copies the skills **spec-driven-dev** (the `/dev` command),
   **git-branching**, **english-comments** and **js-doc** into
   `~/.pi/agent/skills/`.
3. Copies the agents **builder**, **explorer** and **reviewer** into
   `~/.pi/agent/agents/`.
4. Writes `~/.pi/agent/pi-ollama.json` from the template (only if missing).
5. Installs the npm packages (`pi-metrics`, `@narumitw/pi-caffeinate`,
   `pi-web-access`, `@juicesharp/rpiv-todo`) through `pi install` (best
   effort; skipped with `--no-npm` or if `pi` is not on PATH yet).

Flags: `--force` overwrites skills/agents/config (config is backed up first),
`--no-npm` skips package installation, `--help` shows usage. The installer
never overwrites an existing `pi-ollama.json` or `settings.json` unless you
pass `--force`.

### After installing

1. Edit `~/.pi/agent/pi-ollama.json` and set `baseUrl` to your `llm` server,
   e.g. `http://192.168.1.10:9999`.
2. If pi had no `settings.json` before, the template already sets
   `defaultProvider: "ollama"`, a default model and thinking level — adjust
   them to what your server declares (see `stack/config/README.md`).
3. Open `pi`: the `ollama` provider registers automatically from the server
   catalog. Pick a model with `/model`, and try `/dev <request>` for the
   spec-driven workflow.

## Server — the `llm` service

The server lives in its own repo:
[m0rtadelo/llm](https://github.com/m0rtadelo/llm). Short version:

1. Clone it and install the dependency: `pip install aiohttp`.
2. Put `config.json` + `models.json` in `~/.config/llm/` (Windows:
   `%USERPROFILE%\.config\llm\`).
3. Run it: `python llm.py serve` (or the platform launchers: `llm.bat` on
   Windows, the `llm` script / menu-bar app on macOS).

Full details — architecture, engine lifecycle, endpoints, thinking control —
in [llm-service.md](llm-service.md), and the model catalog in
[models.md](models.md).

## Verify

- Server: `curl http://<server>:9999/api/version` → `{"version":"0.1.0"}`
- Client: `pi --list-models` (or open pi and run `/model`) — the server
  catalog should appear, with thinking levels and capabilities already wired
  from `/api/show`.