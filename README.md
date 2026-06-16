# Godot Game Skills

Self-contained Codex and Claude Code skills for building playable, polished **Godot 4.6 (GDScript)** games. Install the skills, then ask your agent to use `godot-game-director`; the director routes gameplay, graphics, UI, asset generation, audio, debugging, and release verification without requiring users to choose every specialist skill manually.

The package includes the runtime materials agents need: `SKILL.md` files, references, checklists, prompt templates, helper scripts, and a Godot 4.6 GDScript project scaffold bundled inside the relevant skill folders.

Skill pack by [HBilal Khan](https://x.com/hbilal_yusafzai). Inspired by [threejs-game-skills](https://github.com/majidmanzarpour/threejs-game-skills) by Majid Manzarpour.

## Requirements

- **Godot 4.6** (`godot` on `PATH`, or set `$GODOT`, or the macOS app at `/Applications/Godot.app/Contents/MacOS/Godot`). The skills target the standard (GDScript) build.
- **Python 3** for the packaged helper scripts (scaffold generator, viewport QA wrapper, report auditor).
- Export templates (matching your Godot version) only when you run release exports.

## Install

Install all skills for Codex:

```bash
npx skills add hbilal9/godot-game-skills --skill '*' -a codex -g -y
```

Install all skills for Claude Code:

```bash
npx skills add hbilal9/godot-game-skills --skill '*' -a claude -g -y
```

If your installed `skills` CLI does not support the Claude Code target, install from a cloned checkout with `./install.sh --claude`.

For local development from a cloned checkout:

```bash
./install.sh --codex
./install.sh --claude
./install.sh --all
```

The local installer copies `skills/` into the selected agent skills directory. It skips same-named skills unless you pass `--force`, and it never removes unrelated user skills unless `--prune-managed` is explicitly requested.

```bash
./install.sh --codex --force
```

## Use The Skills

After installing, open Codex or Claude Code in an empty project folder, or in an existing Godot game you want to improve. Then prompt the agent with the outcome you want and name the director skill:

```text
Use godot-game-director to build a premium futuristic tower defense game from scratch.
Automatically use the relevant gameplay, graphics, UI, asset generation, audio, debug,
and QA skills. Build a playable loop first, then iterate until it passes import/run,
mobile, visual, UI, performance, and release checks.
```

The agent should:

- Load `godot-game-director` first for broad game work.
- Load sibling skills for gameplay systems, AAA graphics, UI, debug/profile, QA/release, 3D generation, image generation, and audio generation when the request calls for them.
- Use the bundled scaffold internally when starting from an empty folder.
- Create or update the Godot project (`project.godot`, scenes, GDScript) in your folder.
- Run imports, in-engine runs, viewport screenshots, nonblank-pixel checks, mobile viewport checks, and QA gates before claiming completion.
- Report the skill-loading ledger, reference ledger, asset/audio sourcing decisions, visual scorecard, and remaining risks for premium work.

Users generally should not need to run the scaffold or QA helper scripts directly. Those scripts are packaged so the skills can use them as part of the workflow.

## Optional API Keys

The core Godot skills work without paid API keys. When keys are missing, the director should report the credential probe output, skip external generation, and fall back to procedural/local assets. Add keys only when you want the agent to generate external models, images, or audio.

Never commit API keys or put them in shipped game code. These skills use provider APIs from local agent tooling, then import generated assets into your Godot project.

| Provider | Skill | Environment variable | Use cases | Key setup |
| --- | --- | --- | --- | --- |
| Tripo API | `godot-3d-generator` | `TRIPO_API_KEY` | Text/image/multiview to 3D, game-ready GLB/FBX hero models, vehicles, props, buildings, weapons, textures, rigging, animation, stylization, mesh conversion, post-processing. | [Tripo quick start](https://platform.tripo3d.ai/docs/quick-start) and [Tripo API overview](https://www.tripo3d.ai/api). |
| Gemini image API | `godot-image-generator` | `GEMINI_API_KEY` | Concept art, image-to-3D source images, texture references, decals, skies, backgrounds, icons, logos, GUI art, title/menu art. | [Gemini API key docs](https://ai.google.dev/gemini-api/docs/api-key) and [Google AI Studio keys](https://aistudio.google.com/app/apikey). |
| ElevenLabs API | `godot-audio-generator` | `ELEVENLABS_API_KEY` | SFX, ambience loops, UI sounds, announcer lines, dialogue TTS, voice conversion, audio cleanup, game audio manifests. | [ElevenLabs quickstart](https://elevenlabs.io/docs/eleven-api/quickstart) and [API authentication](https://elevenlabs.io/docs/api-reference/authentication). |

Set keys in your shell profile, then restart your terminal.

macOS/Linux with `zsh` or `bash`:

```bash
export TRIPO_API_KEY="..."
export GEMINI_API_KEY="..."
export ELEVENLABS_API_KEY="..."
```

For `zsh`, put those lines in `~/.zshrc` or `~/.zprofile`. For `bash`, put them in `~/.bashrc` or `~/.bash_profile`.

Windows PowerShell, persistent for your user account:

```powershell
[Environment]::SetEnvironmentVariable("TRIPO_API_KEY", "...", "User")
[Environment]::SetEnvironmentVariable("GEMINI_API_KEY", "...", "User")
[Environment]::SetEnvironmentVariable("ELEVENLABS_API_KEY", "...", "User")
```

After setting persistent Windows variables, restart your terminal, Codex, or Claude Code so the agent process can see the new environment.

The director skill includes a credential probe that sources common shell profiles before deciding a key is missing:

```bash
bash ~/.agents/skills/godot-game-director/scripts/probe_asset_credentials.sh
```

Provider notes:

- Tripo is optional but useful for high-value 3D surfaces that procedural code alone rarely makes premium: hero vehicles, bosses, weapons, buildings, creatures, props, and textured GLB/FBX assets. Godot imports GLB/glTF natively.
- Gemini image generation is optional but useful before Tripo image-to-3D and for high-quality texture, sky, icon, logo, decal, and GUI sources.
- ElevenLabs is optional but useful for making games feel finished through interaction SFX, ambience, UI feedback, voice, and cleanup.
- Google also supports `GOOGLE_API_KEY`, but these skills standardize on `GEMINI_API_KEY` for clarity.

## Best Entry Points

- Use `godot-game-director` for complete games, major upgrades, premium polish, release-ready work, or anything broad.
- Use `godot-gameplay-systems` for mechanics, architecture, input, camera, physics, scoring, objectives, and game feel.
- Use `godot-aaa-graphics-builder` when the viewport looks basic or the game needs stronger models, materials, lighting, VFX, world detail, or render polish.
- Use `godot-game-ui-designer` for HUDs, menus, overlays, responsive layout, safe areas, icons, touch controls, and text fit.
- Use `godot-debug-profiler` for blank viewports, runtime errors, import issues, resize/mobile bugs, performance, draw calls, primitives, textures, and memory.
- Use `godot-qa-release` for export builds, in-engine verification, screenshots, viewport pixels, mobile checks, release risk reports, and distribution readiness.
- Use `godot-3d-generator` for Tripo API text/image-to-3D models, texture, rigging, animation, conversion, and GLB/FBX game assets.
- Use `godot-image-generator` for Gemini-generated concepts, image-to-3D inputs, textures, decals, skies, backgrounds, icons, logos, GUI art, and title/menu art.
- Use `godot-audio-generator` for ElevenLabs SFX, ambience, UI sounds, voice/TTS, voice conversion, cleanup, and Godot audio integration.

For most user-facing game requests, start with `godot-game-director` and let it pull in the specialists.

## Expected Evidence

For meaningful Godot work, the skills should gather evidence before claiming success:

- `godot --headless --path <project> --import` (no script/parse errors)
- a local in-engine run (`godot --path <project>`)
- output-log scan for `SCRIPT ERROR` / `ERROR:`
- viewport screenshot (`inspect_godot_viewport.py` / the `qa_capture.gd` harness)
- nonblank viewport pixel check
- desktop and mobile viewport pass
- interaction check for the main control path
- performance snapshot (`Performance` singleton) when graphics, assets, shaders, or post-processing changed
- UI text-fit, overlap, safe-area, and touch-target checks when UI changed
- visual scorecard for premium, AAA, showcase, or less-basic claims
- external asset/audio sourcing ledger when generated assets or audio are in scope

Premium/AAA claims should not rely on a static scene, placeholder boxes, generic stat-card HUDs, or unverified screenshots. The game should have an active playable loop and a filled visual scorecard.

## Skill System

- `godot-game-director`: main entrypoint for complete game builds and orchestration.
- `godot-gameplay-systems`: playable loop, architecture, mechanics, entities, controls, camera, physics, and feel.
- `godot-aaa-graphics-builder`: visual scorecard, asset architecture, models, materials, VFX, render polish.
- `godot-game-ui-designer`: HUDs, menus, overlays, responsive UI, icons, safe areas, UI states.
- `godot-debug-profiler`: scene/runtime/render bugs, mobile bugs, performance profiling, renderer metrics.
- `godot-qa-release`: in-engine QA, screenshots, viewport pixels, responsive checks, export build, release risk report.
- `godot-3d-generator`: Tripo API text/image-to-3D, texture, auto-rig, animation, conversion, download, and Godot import guidance.
- `godot-image-generator`: Gemini image generation for concepts, textures, decals, skies, icons, GUI art, and image-to-3D inputs.
- `godot-audio-generator`: ElevenLabs-backed SFX, ambience, UI sounds, voice/TTS, voice conversion, cleanup, and Godot audio integration.

## Packaged Resources

Installed skills are self-contained. They do not depend on root docs, root scaffolds, root prompts, or root checklists.

- `skills/`: the full public package. Each skill owns its required `SKILL.md`, `references/`, `scripts/`, and `assets/`.
- `skills/godot-gameplay-systems/assets/godot-game/`: packaged Godot project scaffold used by the skills when starting from an empty project.
- `skills/godot-qa-release/scripts/inspect_godot_viewport.py`: packaged viewport QA inspector used by QA workflows.
- `scripts/`: local validation helpers for maintainers.
- `install.sh`: local installer for working on this checkout.

## Maintainer Checks

Validate this workflow repository:

```bash
npm run check:scripts
npm run validate:skills
```

Maintainers can run packaged helpers directly when testing the skill package, but normal users should interact through agent prompts:

```bash
python3 skills/godot-gameplay-systems/scripts/create_godot_game.py ../my-godot-game
godot --headless --path skills/godot-gameplay-systems/assets/godot-game --import
python3 skills/godot-qa-release/scripts/inspect_godot_viewport.py --project skills/godot-gameplay-systems/assets/godot-game --out artifacts/qa --mobile
```

## License

MIT. See [LICENSE](LICENSE).
