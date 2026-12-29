# OpenMaps MCP

OpenMaps exposes its whole control surface over MCP in two ways:

- the **app hosts an MCP-over-HTTP endpoint** (release and debug), and
- `tool/openmaps_cli` is a small, pure-Dart **stdio MCP server** (the *bridge*) that translates
  stdio MCP into the app's JSON-lines control channel.

Both give agents the same four tools, so the *drive → screenshot → compare → fix* workflow
(AGENTS.md §Driving the app) does not change with the transport.

Enable either from **Settings → Developer → Control server (MCP)** (off by default; the app shows
the address, token and steps in place).

## Direct: the in-app MCP endpoint

A release build binds `0.0.0.0` and requires the token shown in settings; a debug/profile build
binds loopback only. Point an HTTP-capable MCP client at `POST /mcp`:

```json
{
  "mcpServers": {
    "camelusmaps": {
      "url": "http://192.168.1.42:7982/mcp",
      "headers": { "Authorization": "Bearer <token>" }
    }
  }
}
```

`camelusmaps_screenshot` here uses the app's own capture (which composites the live Mapbox view), so
no adb is needed. The transport is the stateless subset of MCP Streamable HTTP: a JSON-RPC message
(or a batch) in, a JSON response out; notifications return `202`.

## Bridge (stdio MCP clients)

For clients that only speak stdio MCP, or to drive a device over USB, run the bridge:

```sh
# release build, same network (token from settings):
dart run tool/openmaps_cli/bin/openmaps_cli.dart mcp \
    --connect 192.168.1.42:7981 --token <token>

# debug/profile build over USB:
adb forward tcp:7981 tcp:7981
dart run tool/openmaps_cli/bin/openmaps_cli.dart mcp --connect 127.0.0.1:7981
```

Example MCP client configuration:

```json
{
  "mcpServers": {
    "camelusmaps": {
      "command": "dart",
      "args": ["run", "tool/openmaps_cli/bin/openmaps_cli.dart", "mcp", "--connect", "192.168.1.42:7981", "--token", "<token>"]
    }
  }
}
```

With several devices attached, pass `--serial <adb-serial>` (used for the screenshot capture).
The bridge's `camelusmaps_screenshot` tries `adb exec-out screencap` first (so the Mapbox platform
view is captured over USB) and falls back to the in-app `ui.screenshot`.

## Tools

| Tool | Arguments | Result |
|---|---|---|
| `camelusmaps_list_commands` | — | the live command registry (`id` + `description`) |
| `camelusmaps_execute` | `{method, params?}` | dispatches any command id — the same path a tap takes |
| `camelusmaps_state` | — | app snapshot (ready, build mode, camera, style, traffic, config flags) |
| `camelusmaps_screenshot` | `{path?}` | a PNG **image** block; falls back to the in-app `ui.screenshot` path |

`camelusmaps_execute` is the workhorse: every user-visible action is a command id (search, place,
route, nav, map, layers, `ui.*` synthetic input), so an agent never needs a gesture. See
[`control-protocol.md`](control-protocol.md) for the full command list.

Synthetic input goes through the same registry:

```json
{"name":"camelusmaps_execute","arguments":{"method":"ui.tap","params":{"x":70,"y":115}}}
{"name":"camelusmaps_execute","arguments":{"method":"ui.swipe","params":{"fromX":205,"fromY":850,"toX":205,"toY":400}}}
{"name":"camelusmaps_execute","arguments":{"method":"ui.back"}}
```

## Modes

- **In-app (HTTP)** — the app hosts `POST /mcp`; no host process. Best for HTTP MCP clients.
- **Bridge** (`--connect host:port`) — drives a real app through the JSON-lines control channel;
  needed for stdio-only clients and over USB.
- **Headless** — *not implemented yet.* The plan (M9.3) wants a mode that "runs the app logic
  against `data/fakes/` — no emulator, no keys". The obstacle: the command registry lives in the
  Riverpod/Flutter state layer (`flutter_riverpod` → `dart:ui`), so it cannot run in a plain
  `dart run` process. Options considered:
  1. run the CLI as a Flutter tool under the Flutter SDK (headless engine), or
  2. make the state/command core Flutter-free (pure-Dart `riverpod`) so `dart run` works.

  The tool surface is identical in both modes, so choosing (1) or (2) does not change agent
  workflows. `--headless` currently exits with a clear message rather than pretending to work.

## Acceptance

`tool/openmaps_cli/acceptance/mcp_flow.py` drives one complete flow **entirely through MCP** — the
handshake, `camelusmaps_state`, `camelusmaps_list_commands`, then `search.query` → `place.select` →
`route.plan` → `nav.start {live}` → `camelusmaps_screenshot` → `nav.stop` — against the live app:

```sh
adb shell am start -n app.camelus.maps/.MainActivity --es openmaps.control.port 7981
adb forward tcp:7981 tcp:7981
python3 tool/openmaps_cli/acceptance/mcp_flow.py
```

## Notes

- The MCP core (`McpServer`, `buildTools`, `ControlClient`) is pure Dart under
  `lib/control/mcp/`, shared by the in-app endpoint and the bridge, and unit-tested without a
  process or socket (`test/tool/mcp_server_test.dart`, `test/control/mcp_http_server_test.dart`).
- It never opens the channel itself: the app starts the line server (port `7981`) and the MCP
  endpoint (port `7982`) only while the in-app **Control server (MCP)** setting is on. Both stop
  when the setting is off, so the app stays lightweight.
- **Auth:** the setting-enabled (release) server requires the shared token shown in settings — a
  top-level `"token"` field for the line protocol, `Authorization: Bearer` for MCP. The
  debug/profile `--control` flow does not require one. Anyone who can reach the ports can drive
  the app, so only enable it on a trusted network.

## The in-app voice assistant (an MCP client)

The app also *uses* this MCP surface itself. The voice assistant (tap the microphone in the search
bar; route `/assistant`) is a full-screen plane: it transcribes what you say, sends it to the
inference provider you configured under **Settings → AI assistant → Inference provider**, and
runs the model's tool calls.

The provider is nothing but an OpenAI-compatible chat endpoint — base URL, model id and an optional
key — so any hosted API, gateway or local `llama.cpp`/Ollama/vLLM shim works; nothing is hardcoded.

Its tools are the **same four MCP tools above**, reached in-process (no socket): a spoken request
comes back as `camelusmaps_execute {"method":"search.query","params":{"text":"coffee"}}`, which
dispatches the identical command a tap would. Enabling the control server is *not* required — the
assistant always has its own in-process MCP server over the command registry — but the behaviour it
drives is exactly what an external agent sees.

Everything the assistant does is therefore also available to an agent, and vice versa: `ai.open`,
`ai.listen`, `ai.transcript`, `ai.ask`, `ai.cancel`, `ai.state`, `ai.provider.get` and
`ai.provider.set` are ordinary commands in the registry (see `control-protocol.md`). The API key is
never returned by a command.
