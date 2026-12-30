# mare

Film / Blender work lives on the dev machine at `C:\Dev\mare` (not the cloud GitHub stub).

## Blender MCP (Cursor)

Install [uv](https://docs.astral.sh/uv/) and the official [Blender MCP server](https://www.blender.org/lab/mcp-server/):

```powershell
cd C:\Dev\mare
.\scripts\install-blender-mcp.ps1
```

That clones `vendor/blender-mcp`, runs `uv sync`, and writes `.cursor/mcp.json` so Cursor can start `blender-mcp` over stdio. You still need Blender **5.1+** with the Lab MCP add-on enabled and its in-Blender server running.

Reference: [blender_mcp setup](https://projects.blender.org/lab/blender_mcp/wiki/Setup)