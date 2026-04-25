# Hatch Empire

A Roblox pet simulator/tycoon with egg hatching, pet collecting, offline earnings, and a hub world.

## Getting Started

### Prerequisites

- Roblox Studio
- VS Code / Cursor
- Pesto (VS Code ↔ Roblox Studio sync)

### Clone

```bash
git clone <your-repo-url>
cd HatchEmpire
```

### Install Pesto

- Install the Pesto extension/plugin you use for Studio ↔ editor syncing.
- Open this folder in VS Code / Cursor.
- Connect Pesto to your Roblox Studio place.

### Sync with Roblox Studio

- In Roblox Studio, enable the Pesto plugin/connection for this experience.
- In VS Code / Cursor, start the Pesto sync session.
- Confirm changes to scripts replicate between Studio and this folder.

## Folder Structure (workspace root)

This repo is laid out like a Roblox DataModel tree (Pesto-synced):

- `ServerScriptService/`: server logic (authoritative game systems)
- `ReplicatedStorage/`: shared ModuleScripts/data used by server and client
- `StarterPlayer/`: client scripts (UI + input)
- `StarterGui/`, `StarterPack/`: UI assets and starter tools
- `Workspace/`: world instances
- `Lighting/`, `SoundService/`, `Teams/`, etc.: service containers synced from Studio

## Notes

- `sourcemap.json` is intentionally ignored (generated/changes frequently).
- `.pesto_id` is ignored (local Pesto workspace identifier).

