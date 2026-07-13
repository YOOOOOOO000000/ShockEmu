# ROG Strix Scar 18 — Ultra Gaming Optimizer

A one-click Windows optimization pack for the **ASUS ROG Strix Scar 18**, tuned for
low latency in **Rainbow Six Siege, Fortnite, Valorant, CS2, and Roblox**.

The batch file handles everything that can be safely automated. BIOS, GPU
overclocking, and Armoury Crate settings live in firmware/vendor software and
**must be done by hand** — those steps are documented below so nothing is left out.

---

## Files

| File | Purpose |
|------|---------|
| `ROG-Strix-Scar-18-Ultra-Optimizer.bat` | Applies all safe tweaks. Creates a restore point first. |
| `ROG-Strix-Scar-18-Revert.bat` | Undoes every change, back to Windows defaults. |

## How to run

1. Right-click `ROG-Strix-Scar-18-Ultra-Optimizer.bat` → **Run as administrator**
   (it will self-elevate if you just double-click it).
2. **Plug in the AC adapter first** — several tweaks favor maximum performance and
   are meant for gaming on wall power.
3. Follow the prompts. It creates a **System Restore point** (`ROG-Optimizer-PreTweak`)
   before touching anything.
4. **Reboot** when it finishes — HAGS and frame-pacing need a restart.

To undo: run the revert script, or use **System Restore → `ROG-Optimizer-PreTweak`**.

---

## What the batch file changes (and why)

| Area | Change | Why it helps |
|------|--------|--------------|
| Power | Ultimate Performance plan; CPU min 100%; no core parking; PCIe ASPM off; USB selective suspend off | Keeps CPU/PCIe at full clocks, no wake-up latency |
| CPU | Power throttling off; `Win32PrioritySeparation` foreground boost | Foreground game keeps the cores |
| MMCSS | `SystemResponsiveness=0`, Games task GPU/CPU priority raised | Games get first claim on CPU/GPU |
| GPU | Hardware-Accelerated GPU Scheduling (HAGS) on | Lower render-queue latency on RTX 40/50 |
| Game capture | Game Mode on, **GameDVR/Game Bar recording off** | Removes a background FPS tax |
| Network | **Nagle's algorithm off** (all adapters); TCP heuristics/ECN/timestamps off; RSS on; `NetworkThrottlingIndex` off | Lower, more consistent network latency |
| DNS | Cloudflare `1.1.1.1` / `1.0.0.1` + cache flush | Faster name resolution, snappier connects |
| Wi-Fi | Wireless adapter → **Maximum Performance** | Stops the Wi-Fi radio power-saving that spikes ping |
| Input | **Mouse acceleration off** (Enhance Pointer Precision) | 1:1 aim for R6/Valorant/CS2 |
| Background | DiagTrack (telemetry) + SysMain disabled; startup delay off; temp cleared | Fewer background CPU/disk wakeups |

**Not touched, on purpose:** Windows Defender, Windows Update, and the firewall stay
enabled. Disabling them for "FPS" is a real security risk for very little gain.

---

## Manual steps the batch file can't do

### 1. BIOS / UEFI  (tap `F2` or `Del` while booting)
The Scar 18's real headroom is unlocked here, not from a script.

- **Memory:** enable **XMP** (Intel) / **EXPO** (AMD) → runs RAM at its rated speed.
  This is the single biggest 1%-low/latency win most people leave off.
- **Resizable BAR:** ensure it's **Enabled** (helps modern GPUs).
- **CPU C-States:** for the lowest, most consistent latency you can set C-States to
  a shallower depth — the trade-off is a bit more idle heat/power. Leave on default
  if you value battery/temps.
- **Fan / thermal:** set the platform to its performance fan profile so clocks don't
  thermal-throttle mid-match.
- Save with `F10`.

### 2. Armoury Crate  (ASUS software)
- **GPU Mode → Ultimate** (a.k.a. MUX / dGPU-only). This routes the display straight
  off the NVIDIA GPU, bypassing the iGPU — a genuine latency + FPS gain. Requires a
  reboot and disables Optimus battery savings, so switch back to **Standard/Optimus**
  when unplugged.
- **Operating Mode → Turbo** (or **Manual** for a custom fan curve).
- Update GPU/chipset/Wi-Fi drivers from the Armoury Crate update tab.

### 3. NVIDIA Control Panel → Manage 3D Settings
- **Power management mode:** *Prefer maximum performance*
- **Low Latency Mode:** *Ultra*
- **Vertical sync:** *Off* (use in-game FPS cap instead)
- **Monitor Technology:** *G-SYNC* on if your panel supports it
- Set these globally, then confirm per-game for the five titles.

### 4. GPU overclock (optional, do it deliberately)
Use **MSI Afterburner**. Start conservative and test for stability:
- Core clock **+100–150 MHz**, Memory **+300–500 MHz**, Power limit to max.
- Run a benchmark/stress test; drop the offsets if you see artifacts or crashes.
- A laptop GPU is thermally limited — undervolting the core curve often gives more
  sustained clocks (and lower temps) than a raw overclock.

### 5. Windows display
- Set the internal panel to its **maximum refresh rate** (Settings → Display →
  Advanced display). The Scar 18 ships with a fast panel — Windows sometimes defaults
  it lower.

---

## Per-game settings for lowest latency

| Game | Key settings |
|------|--------------|
| **Rainbow Six Siege** | DirectX 12/Vulkan renderer, **NVIDIA Reflex = On+Boost**, cap FPS below your refresh, Render Scaling 100%, V-Sync off |
| **Fortnite** | **Performance Mode** (not DX12) for max FPS, **Reflex Low Latency = On+Boost**, cap FPS to your refresh, disable background/replays |
| **Valorant** | **NVIDIA Reflex = On + Boost**, raw input buffer on, multithreaded rendering on, cap FPS, material/detail low |
| **CS2** | Launch options `-high`, **NVIDIA Reflex enabled**, uncap or high FPS cap, low-latency settings, disable V-Sync |
| **Roblox** | Full screen, cap FPS to refresh (via FastFlags/limiter), lower graphics quality slider for CPU headroom |

General rule for competitive: **enable NVIDIA Reflex whenever the game offers it** and
**cap FPS a few frames below your refresh rate** — that combination gives the lowest,
most consistent click-to-photon latency, more than any registry tweak.

---

## Reverting

- **Preferred:** run `ROG-Strix-Scar-18-Revert.bat` (undoes every scripted change).
- **Full rollback:** System Restore → pick **`ROG-Optimizer-PreTweak`**.
- BIOS/Armoury Crate/NVIDIA changes are reverted in their own tools (or "Load
  Optimized Defaults" in BIOS).

## Notes & safety

- Everything the script does is reversible; it never disables security software.
- The aggressive power settings assume you game **plugged in**. On battery, run the
  revert script or switch Windows back to Balanced for normal battery life.
- Tested targets are Windows 11 on the ROG Strix Scar 18; the tweaks are generic
  enough to apply to other Windows 11 gaming laptops.
