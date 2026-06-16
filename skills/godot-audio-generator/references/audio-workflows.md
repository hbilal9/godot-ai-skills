# Godot Audio Workflows

Use this reference before generating or integrating audio for a game.

## Audio Planning

Create an audio matrix before generating files:

| Category | Required events | Asset count | Loop? | Runtime bus |
| --- | --- | ---: | --- | --- |
| UI | hover, confirm, cancel, pause, fail | 3-8 | no | UI |
| Movement | jump, dash, boost, landing, drift | 3-10 | sometimes | SFX |
| Interaction | pickup, hit, shield, score, checkpoint | 4-12 | no | SFX |
| Threat | enemy attack, warning, impact, boss cue | 4-12 | no | SFX |
| Ambience | room tone, wind, engines, crowd, weather | 1-4 | yes | Ambience |
| Voice | announcer, boss, tutorial, combat barks | optional | no | Voice |

For a first premium pass, generate at least:

- 1 ambience loop.
- 3 UI sounds.
- 5 gameplay SFX tied to real events.
- Optional voice only if the design benefits from dialogue or callouts.

## Prompting

Good prompts specify source, transient, tail, mix density, genre, and gameplay use:

```text
short [event] sound for [game genre], [material/source], clear transient, [tail length], no music, no voice, readable under gameplay mix
```

Examples:

- `short shield absorb impact for sci-fi boss fight, glassy plasma hit, bright transient, low sub thump, 0.8s tail, no music, no voice`
- `looping abandoned cathedral ambience for dark fantasy arena, distant wind through stone arches, subtle torch crackle, no melody, seamless loop`
- `tiny premium menu confirm click, soft mechanical latch, warm sparkle tail, no harsh beep`

Avoid prompts that are only mood words (`epic`, `AAA`, `cool`). Name the gameplay event.

## Generation Strategy

- Generate short SFX individually instead of one long mixed file.
- Make loops deliberately with `--loop`; test them looping in the game.
- Avoid music inside SFX prompts unless the user asked for music.
- Keep UI sounds quieter and shorter than gameplay SFX.
- Generate variants for high-frequency events to avoid repetition.
- Normalize in the game through bus volume, not by editing every file manually during early iteration.

## Voice Strategy

Use TTS when the line can be generated from text and exact acting is less important.

Use voice-change when:

- The user or agent can record a scratch performance.
- Timing, breaths, laughter, anger, fear, or delivery need to be preserved.
- A boss, announcer, narrator, or character line needs stronger acting than text prompt alone.

Clean noisy scratch recordings with `isolate` before conversion unless `voice-change --remove-background-noise` is sufficient.

Do not generate or convert voices that imply impersonation of a real private person. For characters, describe a fictional voice style or use a licensed/available voice ID.

## Import Settings

Save generated files under `assets/audio/{sfx,ambience,voice}/`; Godot imports them automatically and exposes them as `res://assets/audio/...`.

- **SFX / UI: `.wav`** — short one-shots import cleanly with low latency. In the Import dock leave Loop off. The scaffold uses uncompressed WAV streams; keep one-shots short.
- **Ambience: `.ogg` (Vorbis)** — long beds stay compressed in memory and loop seamlessly. In the Import dock for the `.ogg`, set the **Loop** option on (Loop Mode = Forward) so the imported `AudioStreamOggVorbis` repeats without a gap, then re-import.
- **Voice: `.ogg`** — compressed, fine for dialogue and barks.
- Re-import after changing any import option; the `.import` sidecar is what the runtime actually loads.

## Runtime Integration

Reference the scaffold's runtime audio example: `assets/godot-game/scripts/systems/audio_system.gd`. It plays an `AudioStreamPlayer` driven by a procedural `AudioStreamWAV` (no bundled asset needed) and varies pitch per event. Replace the generated stream with imported `.ogg`/`.wav` assets from this skill — the trigger points stay the same.

Use a small audio manager instead of scattered `AudioStreamPlayer.new()` calls once a game has more than a few sounds:

- Route everything through **audio buses** (`AudioServer`): add `Master`, `SFX`, `UI`, `Ambience`, `Voice`, `Music` buses; set each player's `bus` property to the matching bus name.
- Expose mute and per-group volume via `AudioServer.set_bus_volume_db()` / `AudioServer.set_bus_mute()` (look buses up with `get_bus_index()`).
- Pick the player node per use: `AudioStreamPlayer` for non-positional UI/ambience/music, `AudioStreamPlayer2D` for 2D positional, `AudioStreamPlayer3D` for 3D spatialized SFX (attenuation, doppler).
- Loop ambience by importing the `.ogg` with the Loop option on, then `play()` once; the imported stream repeats itself. For looping a `.wav`, set `AudioStreamWAV.loop_mode` instead.
- Trigger sounds from gameplay **signals** (e.g. connect a `picked_up` / `hit` / `died` signal to a handler that calls `play()`), not by polling every frame.
- Stop/free old players when restarting scenes to avoid stacked loops (`stop()` then `queue_free()`, or reuse a pooled player and just `stop()`/`play()`).
- Do not trigger the same high-volume SFX every frame; add cooldowns or variant pools (vary `pitch_scale` like the scaffold does).
- Pause/resume with the game pause state: set `stream_paused = true/false`, or set the player node's `process_mode` (`PROCESS_MODE_PAUSABLE` vs `PROCESS_MODE_ALWAYS`) so menu/UI audio keeps playing while gameplay audio pauses with `get_tree().paused`.
- **Web export:** the browser still requires a user gesture before audio can start — start/resume audio from the first input event (button press / tap), not on `_ready()`.

Minimal Godot audio manager shape:

```gdscript
class_name GameAudio
extends Node

@export var streams: Dictionary = {} # id -> AudioStream (assigned in the inspector)

var _players: Array[AudioStreamPlayer] = []

func _ready() -> void:
    # Pre-create a small pool of pausable players on the SFX bus.
    for i in 8:
        var p := AudioStreamPlayer.new()
        p.bus = "SFX"
        p.process_mode = Node.PROCESS_MODE_PAUSABLE
        add_child(p)
        _players.append(p)

func play(id: StringName, bus: StringName = &"SFX", volume_db: float = 0.0) -> void:
    var stream: AudioStream = streams.get(id)
    if stream == null:
        return
    for p in _players:
        if not p.playing:
            p.stream = stream
            p.bus = bus
            p.volume_db = volume_db
            p.play()
            return

func set_group_volume(bus: StringName, volume_db: float) -> void:
    AudioServer.set_bus_volume_db(AudioServer.get_bus_index(bus), volume_db)

func set_muted(bus: StringName, muted: bool) -> void:
    AudioServer.set_bus_mute(AudioServer.get_bus_index(bus), muted)
```

## Verification Checklist

Report pass/fail:

- Files exist under `assets/audio/...` and import cleanly (`.import` sidecars present, no import errors in the Godot output log).
- Main gameplay events trigger the expected sounds via signals.
- Ambience loop starts, loops (Loop import option set), and stops cleanly.
- Pause/restart does not stack duplicate loops (old players stopped/freed).
- Web-export user gesture unlock is handled (audio starts on first input, not `_ready()`).
- Volume/mute controls affect the right buses.
- Desktop and mobile targets are considered; web export gesture unlock verified if HTML5 export is in scope.
- Godot output log has no decode/import/`ERROR:` lines for audio.

## Final Evidence

Include:

- Audio matrix with generated file paths.
- Prompt/text/input/source for every generated or processed file.
- Duration, loop flag, output format, voice ID when applicable.
- Runtime trigger mapping (signal -> sound -> bus).
- Verification notes and remaining gaps.
