SQUAD TEST - desktop build

Windows: unzip the whole folder, run SquadTest.exe. Windows may warn that the
app is from an unknown publisher (it isn't code-signed): click "More info",
then "Run anyway".
Linux: run ./SquadTest.x86_64

Tuned for a mid-range graphics card (target: Radeon RX 5600 XT, 16 GB RAM):
  - Full renderer on Vulkan (AMD's most mature driver path for this card).
  - Starts in fullscreen at your monitor's resolution, vsynced to its refresh
    rate. F11 or Alt+Enter switches to a window (remembered).
  - HIGH graphics: 4x MSAA, soft shadows, high-quality ambient occlusion,
    volumetric mist that lamps and lights throw beams through at night.
  - F2 in game switches HIGH / LOW graphics. The HUD shows DESKTOP when the
    full renderer is running.

Weak or integrated graphics? Use SquadTest-LowEnd (.bat on Windows, .sh on
Linux): the same game on the browser's lighter renderer.

AMD tip: keep Radeon Software (Adrenalin) up to date; old drivers are the
usual cause of a Vulkan game failing to start. If it still won't start, use
SquadTest-LowEnd.

Settings (graphics, reticle, last map, fullscreen) are saved per user,
separately from the browser version.
