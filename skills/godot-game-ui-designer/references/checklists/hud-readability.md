# HUD Readability Checklist

- Player health/status is readable during normal movement and high-action moments.
- Objective/progress information is visible without competing with threats or pickups.
- Text contrast remains legible over bright, dark, and moving scene backgrounds (use a `StyleBox` backing panel or text outline/shadow via theme constants).
- Critical status changes have at least two feedback channels when useful: shape, color, motion, sound, or text.
- Meters, timers, and counters have fixed-width or stable containers (`custom_minimum_size` / monospace font / right-aligned labels).
- HUD placement avoids the player focal area and likely spawn/threat lanes.
- HUD scale is appropriate for desktop, laptop, and mobile viewports (driven by content scale, not per-viewport font hacks).
- Touch controls and HUD elements do not overlap each other.
- UI transitions (`Tween`/`AnimationPlayer`) do not delay input response or hide the next player decision.
- Screenshot review confirms HUD readability before and after interaction.
