# Digital Clock / Alarm / Stopwatch / Timer (EMU8086, Real-Mode)

A single-file 8086 assembly program for **EMU8086** that implements a console-only digital time suite:

* **Real-Time Display** with **12h/24h toggle** and manual **time setting**
* **Alarm System** (up to 3 alarms)
* **Stopwatch** (start/resume, pause, reset, lap recording + lap viewer)
* **Countdown Timer** (set, start, pause/resume, cancel, finish alert)

The code demonstrates **procedures**, **macros**, **arrays**, and **stack discipline**, and uses DOS/BIOS interrupts only.

## Project Members

1. **Maliha Rahman**  
   GitHub: [MALIHA022](https://github.com/MALIHA022)

2. **Md. Saadat Rahman**  
   GitHub: [MD-SAADAT-RAHMAN](https://github.com/MD-SAADAT-RAHMAN)

3. **Mohammad Jabir Safa Khandoker**  
   GitHub: [safa-jsk](https://github.com/safa-jsk)

---

## 1) Requirements

* **EMU8086** (or MASM/TASM in DOSBox with minor adjustments)
* Real-mode, text console. No external libraries.

> The program is self-contained in one `.asm` file. Use the default small memory model.

---

## 2) Build & Run (EMU8086)

1. Open EMU8086 → **File → New → Empty** and paste your `.asm` contents.
2. **Compile** (Assemble) → fix any local path prompts if asked.
3. **Run**. The main menu will appear in text mode.

---

## 3) Main Menu

```
========== DIGITAL CLOCK ==========
1) Real Time Display
2) Alarm System
3) Stopwatch
4) Timer
0) Exit
Select Option:
```

Press the digit for the desired module.

---

## 4) Controls (Quick Reference)

### Real-Time Display (menu option `1`)

* **T** / **t** – Toggle **12h/24h**.
* **S** / **s** – **Set time** (HH\:MM\:SS).
* **0** – Return to main menu.

> Time advances using the BIOS tick counter. You can fine-tune the speed via `ticks_per_second` (see **Timing** below).

### Alarm System (menu option `2`)

* Sub-menu:

  * **1** – **Set Alarm** (choose slot **1–3**, then HH, MM, SS).
  * **2** – **View Alarms** (lists active alarms).
  * **0** – Back to main menu.

When the current time matches an active alarm, a highlighted **“**\* ALARM TRIGGERED \***”** message appears with the trigger time.

### Stopwatch (menu option `3`)

* Sub-menu (top level):

  * **1** – Start/Resume Stopwatch
  * **3** – Reset Stopwatch
  * **5** – View Lap Times
  * **0** – Back to main menu

* While **running** (on-screen running menu):

  * **1** – Pause/Resume
  * **2** – Record Lap
  * **3** – Clear Lap Times
  * **4** – Reset Stopwatch (time + laps)
  * **5** – View Lap Times
  * **0** – Stop stopwatch and return

> Laps are stored in arrays (max 2 laps in this version). The lap viewer lists them with their HH\:MM\:SS.

### Timer (menu option `4`)

* Sub-menu:

  * **1** – Set Timer (HH\:MM\:SS)
  * **2** – Start Timer
  * **0** – Back to main menu

* While **running**:

  * **P/p** – Pause/Resume
  * **C/c** – Cancel (resets and returns)

When time reaches **00:00:00**, it beeps and shows **“**\* TIMER FINISHED! \***”**.

---

## 5) What the Code Demonstrates

### Macros

* **Register save/restore**: `SAVE_STATE` / `LOAD_STATE`
* **Printing**:

  * `PRINT_CHAR` (INT 21h / AH=2)
  * `PRINT_LINE` (INT 21h / AH=9, `$`-terminated)
  * `NEW_LINE` (CR LF via `PRINT_CHAR`)
  * `PRINT_NUM` – prints an 8-bit number **zero-padded to 2 digits** (00–99)
* **Screen & Cursor**:

  * `CLEAR_SCREEN` (INT 10h / AH=0, AL=3)
  * `SET_CURSOR row, col` (INT 10h / AH=2)

### Procedures (selected)

* **GET\_TICKS** – BIOS ticks (INT 1Ah, AH=00), used for timing.
* **DISPLAY\_TIME** – formats HH\:MM\:SS with 12h/24h logic + AM/PM.
* **SET\_TIME** – interactive HH/MM/SS set with validation.
* **INCREMENT\_TIME** – cascaded ++ for secs/mins/hrs (24-hour wrap).
* **ALARM SYSTEM**: `SET_ALARM`, `VIEW_ALARMS`, `CHECK_ALARMS`, `DISPLAY_ALARM_TRIGGERED`.
* **TIMER**: `SET_TIMER`, `START_TIMER`, `DISPLAY_TIMER`, `DECREMENT_TIMER`.
* **STOPWATCH**: `START_STOPWATCH`, `INCREMENT_STOPWATCH`, `DISPLAY_STOPWATCH`,
  `RECORD_LAP`, `VIEW_LAPS`, `RESET_LAP_TIMES`, plus **running-state** helpers.

### Arrays & State

* **Alarms**: 3 slots each for `alarm_hour/minute/second/active`.
* **Stopwatch laps**: arrays `lap_hour/minute/second` for **2** laps.
* Each module has its own state flags (`*_running`, `*_paused`, `*_finished`).

### DOS/BIOS interrupts

* **INT 21h** (DOS): keyboard input, character & string output.
* **INT 10h** (BIOS video): clear screen, set cursor.
* **INT 16h** (BIOS keyboard): **non-blocking** key check (AH=1) + read (AH=0).
* **INT 1Ah** (BIOS time): system tick counter for timing.

---

## 6) Timing & Configuration

This project uses the BIOS tick counter at \~18.206 Hz.

* Variable: `ticks_per_second`

  * **Default**: `1` (advances every tick, i.e., \~18x real speed — useful for fast demos).
  * Set to **18** for \~real-time 1-second steps (on most setups).
* Real-time, stopwatch, and timer loops:

  * Sample the current tick (`curr_tick`)
  * Compare with the previous tick (`prev_tick`)
  * Accumulate into `tick_accum` and carry out a 1-second update when it reaches `ticks_per_second`.

> For more precise real-time feel in EMU8086, set `ticks_per_second db 18`.

---

## 7) File Layout (Top-Level Blocks)

* **Macros**: Save/restore, print helpers, screen control, input helpers
* **Data**: All UI strings, state bytes, arrays
* **MAIN**: main menu loop, dispatch to modules
* **Real-Time**: display loop, 12h/24h toggle, set time, alarm check
* **Alarm System**: set/view 3 alarms, trigger display
* **Timer**: set/start, pause/resume, cancel, finish flow
* **Stopwatch**: run-loop, pause/resume, laps, reset, viewer

---

## 8) Customization Tips

* **Adjust speed**: set `ticks_per_second db 18` for \~1s steps (vs. the demo-fast default `1`).
* **Increase lap capacity**:

  * Change `stopwatch_lap_count` limit from 2 to your desired **N**.
  * Resize `lap_hour/minute/second` arrays to length **N**.
  * Update loops comparing `CL` with `stopwatch_lap_count`.
* **More alarms**:

  * Extend `alarm_*` arrays, update loops with new limit.
* **24h only**:

  * Set `is_24h_mode db 1` and remove `AMPM_PRINT` calls.
* **Cursor placement**:

  * Modules use `SET_CURSOR` to place outputs. Adjust rows/cols to taste.

---

## 9) Troubleshooting

* **Strings must be `$`-terminated** for `PRINT_LINE` (INT 21h / AH=9).
* **Input**: numeric reads expect **two digits** (e.g., “07”). Out-of-range values are clamped/reset as coded.
* **Timing feels too fast or slow**: tweak `ticks_per_second` (typical real-time ≈ **18**).
* **EMU8086 display glitches** after many updates: use `CLEAR_SCREEN` occasionally or adjust cursor placement to overwrite the same line.
* **Stuck in a sub-menu**: most sub-menus accept the documented keys only; press the **documented “Back/Stop/0”** key to return.

---

## 10) Learning Notes

This code is designed for microprocessor coursework:

* **Procedures**: Encapsulate logic; use `SAVE_STATE`/`LOAD_STATE` to keep registers clean around BIOS/DOS calls.
* **Macros**: Reusable I/O patterns (print character, print line, 2-digit number formatting).
* **Arrays & State**: Show fixed-size storage for alarms and laps, with simple indices and bounds checks.
* **Polling**: Non-blocking key polling (INT 16h AH=1) keeps the time loops smooth.
* **Time base**: BIOS tick-based “soft” timing—simple and portable in real-mode.

---

## 11) License

Use, modify, and share for educational purposes. Attribution appreciated.
