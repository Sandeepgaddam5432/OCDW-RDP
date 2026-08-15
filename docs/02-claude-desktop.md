# 02 — Claude Desktop ni OmniRoute tho ela use cheyyali

Claude Desktop = client / UI. OmniRoute = router. Rendu **nee sonta PC meeda** run avutayi — cloud VM avasaram ledu, RDP avasaram ledu.

Claude Desktop ni OmniRoute ki connect cheyadaniki **rendu different ways** unnayi. Rendu okesari kuda vaadachu — avi different pani chestayi.

| Way | Enti jarugutundi | Eppudu vaadali |
| --- | --- | --- |
| **A. MCP server** | OmniRoute **tools** Claude Desktop lo kanipistayi (routing, providers, combos, memory, evals — 100+ tools). Models still Anthropic nunchi. | Claude tho gateway ni control cheyyali, usage chudali, config marchali |
| **B. Third-party inference gateway** | Claude Desktop **model calls** OmniRoute gundaa velthayi → 268 providers. | Free/alternate models vaadali, rate limits dodgeయాli |

---

## Step 0 — Install Claude Desktop

Download: https://claude.ai/download (Windows + macOS official).

> ⚠️ Linux ki official build ledu. Linux/headless meeda "Claude Desktop" run cheyyalanukovadam ee project scope kaadu — daaniki **Claude Code** (CLI) vaadu, adi ekkada aina run avutundi.

OmniRoute already running undali (`http://localhost:20128`).

---

## Way A — OmniRoute ni MCP server ga add cheyyi

### A1. Config file edit (stdio)

Windows path:

```
%APPDATA%\Claude\claude_desktop_config.json
```

macOS path:

```
~/Library/Application Support/Claude/claude_desktop_config.json
```

Template ee repo lo undi → [`config/claude_desktop_config.example.json`](../config/claude_desktop_config.example.json)

```json
{
  "mcpServers": {
    "omniroute": {
      "command": "cmd",
      "args": ["/c", "omniroute", "--mcp"]
    }
  }
}
```

- Windows lo `cmd /c` wrapper వాడatam better — direct `omniroute` command PATH resolution fail avvachu.
- macOS/Linux lo just `"command": "omniroute", "args": ["--mcp"]`.

Save chesi **Claude Desktop ni fully quit chesi restart chey** (tray icon nunchi kuda close chey — window close cheyadam saripodu).

### A2. Verify

Claude Desktop lo chat box kinda **tools / connector icon** kanipistundi. Click chesi `omniroute` tools list chudu. Test prompt:

> "List the providers configured in my OmniRoute gateway."

### A3. Alternative — remote MCP (HTTP)

Stdio tho problem vaste, Claude Desktop lo **Settings → Connectors → Add custom connector** vaadi:

```
http://localhost:20128/api/mcp/stream
```

---

## Way B — Third-party inference gateway

Idi Claude Desktop model requests ni OmniRoute ki route chestundi.

1. OmniRoute dashboard → **API keys** → oka access key create chey (copy chey).
2. Claude Desktop → **Settings → Developer** → **Configure Third-Party Inference**.
3. Ee values pettu:

   | Field | Value |
   | --- | --- |
   | Connection type | `Gateway` |
   | Gateway base URL | `http://localhost:20128` |
   | Gateway API key | nee OmniRoute access key |
   | Gateway auth scheme | `bearer` |
   | Credential kind | `Static API key` |

4. Save → restart → model picker lo OmniRoute models kanipistayi.

> ⚠️ **Verify chey:** "Configure Third-Party Inference" screen anedi Claude Desktop version prakaram unte/leka undochu, and base URL ki `/v1` suffix kavala/vadda ani gateway build meeda depend avutundi. Rendu try chey (`http://localhost:20128` mariyu `http://localhost:20128/v1`), edi pani chestundo adi kindaki note chey.

**Working config (fill after testing):**

```
Base URL that worked : ____________________
Auth scheme          : ____________________
Date tested          : ____________________
Claude Desktop ver.  : ____________________
```

---

## Troubleshooting

| Problem | Fix |
| --- | --- |
| Tools kanipinchatledu | Claude Desktop **fully quit** chesava? Tray nunchi kuda close chey. JSON valid aa? (trailing comma ledu kada) |
| `spawn omniroute ENOENT` | `cmd /c` wrapper vaadu, leda full path ivvu: `C:\Users\<you>\AppData\Roaming\npm\omniroute.cmd` |
| 401 / unauthorized | OmniRoute key wrong leda expired. Dashboard lo regenerate chey. |
| Connection refused | OmniRoute run avvatledu. `omniroute` start chey, `omniroute doctor` run chey. |
| Models empty | Dashboard lo providers add cheyyaledu. Free providers modata add chey. |

Logs:
- Claude Desktop: `%APPDATA%\Claude\logs\`
- OmniRoute: dashboard → Logs tab

---

## Bonus — Claude Code (CLI) tho same gateway

Claude Desktop kanna Claude Code ki gateway wiring simple:

```powershell
$env:ANTHROPIC_BASE_URL  = "http://localhost:20128"   # no /v1 suffix
$env:ANTHROPIC_AUTH_TOKEN = "<your-omniroute-key>"
claude
```

MCP kuda add cheyyachu:

```powershell
claude mcp add-server omniroute --type http --url http://localhost:20128/api/mcp/stream
```
