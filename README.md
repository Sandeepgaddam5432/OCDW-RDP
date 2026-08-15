# OCDW — OmniRoute + Claude Desktop Workstation

My personal setup, config and docs for running **[OmniRoute](https://github.com/diegosouzapw/OmniRoute)** (free, self-hosted AI gateway) together with **Claude Desktop** on a Windows machine.

> **Note on the old plan:** this repo was originally created for a GitHub-Actions-based RDP tunnel. That approach violates GitHub's Acceptable Use Policies (Actions minutes are for build/test/deploy only, not general-purpose remote desktops) and risks account suspension, so it has been dropped. Everything here runs on hardware you actually control — your own PC, or a legit cloud VM.

---

## What this gives you

| Piece | Role |
| --- | --- |
| **OmniRoute** | Local AI gateway on `localhost:20128`. One OpenAI-compatible endpoint in front of 260+ providers (90+ with a free tier), with quota-aware auto-fallback and token compression. |
| **Claude Desktop** | The client / UI. Connects to OmniRoute two ways — as an **MCP server** (tools) and/or as a **third-party inference gateway** (models). |

Request path:

```
Claude Desktop  ──►  OmniRoute (localhost:20128)  ──►  268 providers
     (client)            (router + fallback)            (Claude, GPT, Gemini, GLM, DeepSeek, Kimi…)
```

---

## Quick start

```powershell
# 1. Install + run OmniRoute (Node 20+ required)
npm install -g omniroute
$env:INITIAL_PASSWORD = "<pick-a-strong-password>"   # IMPORTANT: default admin password is literally CHANGEME
omniroute

# 2. Dashboard opens at http://localhost:20128 — add providers / API keys there

# 3. Sanity check
omniroute doctor
```

Then follow **[docs/02-claude-desktop.md](docs/02-claude-desktop.md)** to wire Claude Desktop into it.

---

## Repo layout

```
docs/
  01-omniroute-setup.md      # install, first run, providers, hardening
  02-claude-desktop.md       # connecting Claude Desktop (MCP + gateway)
config/
  claude_desktop_config.example.json
scripts/
  install-omniroute.ps1      # one-shot Windows installer helper
```

---

## Ground rules for this repo

- ❌ Never commit API keys, tokens or passwords. Use `.env` (git-ignored) or the OmniRoute dashboard.
- ❌ No CI abuse — no RDP tunnels, no crypto mining, no long-running Actions jobs.
- ✅ Everything must be reproducible from the docs in this repo.

## License

MIT
