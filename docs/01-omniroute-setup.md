# 01 — OmniRoute Setup (Windows)

OmniRoute = self-hosted AI gateway. Nee machine meeda run avutundi, oka OpenAI-compatible endpoint istundi, aa endpoint venaka 260+ providers untayi (90+ ki free tier). Quota aipoyinapudu automatic ga next provider ki fallback avutundi.

**Everything is local** — prompts third-party router ki velladu. Idi nee privacy-first preference ki perfect ga match avutundi.

---

## Prerequisites

- **Node.js 20+** and npm — https://nodejs.org (or use Docker instead)
- Windows 10/11 (macOS / Linux kuda works)

---

## Option A — npm (recommended)

```powershell
npm install -g omniroute

# CRITICAL: default dashboard admin password is the literal string "CHANGEME".
# Always set your own before first run.
$env:INITIAL_PASSWORD = "<pick-a-strong-password>"

omniroute
```

Dashboard + API rendu okate port meeda: **http://localhost:20128**

## Option B — Docker

```powershell
docker run -d --name omniroute `
  -p 20128:20128 `
  -e INITIAL_PASSWORD="<pick-a-strong-password>" `
  -v omniroute-data:/app/data `
  diegosouzapw/omniroute
```

---

## First run

1. Browser lo **http://localhost:20128** open chey.
2. Admin password tho login avvu.
3. **Providers** page → API keys add chey, leda OAuth connect chey.
   - Free-forever providers unnayi (Kiro, Pollinations, LongCat…) — credit card avasaram ledu. Start cheyadaniki ivi chalu.
   - Nee sonta keys unte (Groq, Gemini, OpenAI, DeepSeek…) akkada add chey.
4. **Combos** setup chey — ide auto-fallback chain. Ex: free provider modata, adi quota out aithe paid ki jump.
5. Verify:
   ```powershell
   omniroute doctor
   ```

---

## Endpoints cheat-sheet

| Purpose | URL |
| --- | --- |
| Dashboard | `http://localhost:20128` |
| OpenAI-compatible REST | `http://localhost:20128/v1` |
| MCP over HTTP (streaming) | `http://localhost:20128/api/mcp/stream` |
| MCP over stdio | `omniroute --mcp` |

Quick smoke test:

```powershell
curl http://localhost:20128/v1/models -H "Authorization: Bearer <your-omniroute-key>"
```

---

## Hardening (do this)

- ✅ `INITIAL_PASSWORD` set chey — never leave `CHANGEME`.
- ✅ Port 20128 ni **localhost ke pariమitam** cheyyi. Internet ki expose cheyyakు (tunnel/ngrok/pinggy tho public cheyyadam ante nee anni provider keys open cheyyadam).
- ✅ OmniRoute access keys ni `.env` lo pettu — git ki commit cheyyakు.
- ✅ Rotate keys if you ever paste them anywhere.

---

## Keeping it running

Windows lo background service la run cheyyali ante:

```powershell
# simplest: Task Scheduler tho "At log on" trigger pettu
# leda Docker tho --restart unless-stopped vaadu
docker update --restart unless-stopped omniroute
```

Next: **[02-claude-desktop.md](02-claude-desktop.md)**
