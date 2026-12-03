# Assignment 02 — Scripted Live Demo & Oral Defence Quick Sheet (`Way Up!`)

Designed for a **2-person team** (`[Khang]` & `[Hieu]`) delivering a tight **3.5-minute** live evaluation covering cloud health, offline AI gameplay, SQLite persistence, real-time 2-device multiplayer sync, error handling, and oral-defence Q&A (Rubric Criterion **2.8**).

---

## 1. Live Demo Script (3.5 Minutes — 2 Speakers, 2 Phones)

### Team & Device Setup (60 seconds before presenting)
- **Cloud Wake-Up**: Open **`https://way-up.onrender.com/health`** in a browser tab so Render's free-tier container is warm (`{"status":"ok"}` — avoids the ~50s idle spin-up during the live timer).
- **`[Khang]` — Phone A (Host)**: Drives Offline AI demo, SQLite persistence check, and Host room controls (`0:00 – 1:55` lead speaker; co-climbs `1:55 – 3:30`).
- **`[Hieu]` — Phone B (Guest)**: Drives Guest join, invalid room code error check, unique color/settings sync, and live multiplayer commentary (`1:55 – 3:30` lead speaker).

---

### Step-by-Step Click & Speaker Flow

#### `[0:00 – 0:30]` 1. Home Screen, Identity & Bilingual Settings (`30s` — Lead: `[Khang]` on Phone A)
1. **`[Khang]`**: Introduce the game-first Home UI: top-edge profile pill, floating **WAY UP!** title, centered **ONLINE / OFFLINE** buttons, `● ONLINE` cloud badge, and 3 right-edge circular buttons (`📖`, `🏆`, `⚙️`).
2. Tap the **top-left player pill (`✎`)** on Phone A → rename climber (e.g., `Khang`) → tap **Save** (persists immediately to SQLite `device_identity`).
3. Tap **`⚙️` Settings** → toggle **`Tiếng Việt` ↔ `English`** to show instant full-app localization + Sound/Haptics switches → close modal.
4. Tap **`📖` How to Play** briefly (`3s`) to show live rendered previews of the Snowy Rock Hold, Icy Hold, Falling Boulder, and Summit Blizzard → close modal.

#### `[0:30 – 1:30]` 2. Offline Mode vs. 3 Local AI Bots (`60s` — Lead: `[Khang]` on Phone A)
1. **`[Khang]`**: Tap **`OFFLINE`** → **Offline Climb Setup** modal opens.
2. Pick a **Climber Color** swatch (live `ClimberAvatar` updates on its rock pedestal), select **`Medium`** AI difficulty, keep **Falling Boulders `ON`** & **Icy Ledges `ON`**, select **`2m`**, and tap **`▲ Start Climb`**.
3. After the local `3–2–1` countdown, climb using **`◀ LEFT`** and **`RIGHT ▶`**:
   - Show `+10m` rhythmic climbing alongside the 3 colored AI ghosts (`FrostBot`, `CragHopper`, `PeakRunner`) and right-side altitude rail.
   - Pause briefly on a cyan **Icy Hold** (`0.75s` grip bar → `-20m` slide) or dodge a **`⚠ ROCKFALL`** lane warning to demonstrate live physics.
4. Reach **`500m`** (or tap **`Skip Wait ▶`** on the Summit Waiting Overlay once at the peak) → land on **`ResultsScreen`** showing `1ST–4TH` ranked elapsed climb times and **`✓ Personal Record Saved`** → tap **`Back to Home`**.

#### `[1:30 – 1:55]` 3. SQLite Logbook Persistence Across Force-Close (`25s` — Lead: `[Khang]` on Phone A)
1. **`[Khang]`**: Tap **`🏆` Personal Best Ascents** → show the newly recorded run (`500m`, `5000 pts`, exact elapsed seconds).
2. **Swipe-kill / force-close** the app completely from Android Recents, then reopen **Way Up!**.
3. Show that the custom nickname, chosen climber color, and **`🏆` Personal Best Ascents** logbook are **100% preserved** from local `expo-sqlite` (`climb_game.db` in `WAL` mode). Hand off narration to **`[Member 2]`**.

#### `[1:55 – 3:30]` 4. Online 2-Device Multiplayer & Error Handling (`95s` — Lead: `[Hieu]` on Phone B, Host Actions: `[Khang]` on Phone A)
1. **Room Creation & Guardrail (`Phone A`)**: `[Khang]` taps **`ONLINE`** → **`Create Room`** → enters `WaitingRoomScreen` with a 4-char code (e.g., `K7B9`). **`[Hieu]`** points out that **`Need 2+ Climbers to Start`** is disabled (`opacity: 0.35`) when solo.
2. **Invalid Code Error Check (`Phone B`)**: **`[Hieu]`** taps **`ONLINE`** → **`Join Room`** → enters **`0000`** → taps **`Join`** → highlights the graceful inline error (`"Room code not found. Double-check the 4-character code."`) with zero crash.
3. **Valid Join (`Phone B`)**: **`[Hieu]`** enters Phone A's 4-char code → taps **`Join`** → both phones instantly sync `2/4 CLIMBERS` via Render WebSockets.
4. **Unique Colors & Host Settings**:
   - On Phone B, **`[Hieu]`** points out Phone A's color swatch is server-locked (`🔒`) and picks a free color → updates live on both phones.
   - On Phone A, `[Khang]` taps Time Limit **`2m`** → updates read-only on Phone B immediately.
5. **Synchronized Seed & Live Ghost Race**:
   - **`[Hieu]`** taps **`Ready Up!`** on Phone B; `[Khang]` taps **`▲ Start Match (2/4)`** on Phone A → confirms *"Not enough players (2/4). Still want to start?"* → **`Start Anyway`**.
   - **`[Hieu]`** narrates as both phones count down **`3–2–1`** in lockstep and climb the **exact same Mulberry32-seeded mountain** with `20Hz` server-authoritative ghost sync.
   - First phone to `500m` shows the **Summit Waiting Overlay** (`1 / 2 climbers finished`, locked climb time) until the second climber summits → both phones transition simultaneously to the **Final Standings Podium**!

*(Optional 10s Q&A bonus — `[Khang]`: Long-press `WAY UP!` on the Home screen for `1.2s` to open the hidden **Client Inspector** showing Guest `UUIDv4`, Render URL, Socket state, and SQLite record count.)*

---

## 2. "Who Explains What" — 2-Member Architecture & Code Walkthrough Reference

Ownership is split cleanly across the **Client / Storage / Deployment** layer (`[Khang]`) and the **Shared Deterministic Engine / Authoritative Server / Automated QA** layer (`[Hieu]`):

| Owner | Subsystem & Key Repository Files | Oral Defence Walkthrough Summary | Likely Evaluator Q&A |
| :--- | :--- | :--- | :--- |
| **`[Khang]`**<br>*(Mobile Client, 60fps Game Loop, SQLite & Cloud/APK Delivery)* | **1A. 60fps Game Loop, AI Bots & Resilient Socket Client**<br>`apps/mobile/src/screens/GameScreen.tsx`<br>`apps/mobile/src/screens/WaitingRoomScreen.tsx`<br>`apps/mobile/src/screens/ResultsScreen.tsx`<br>`apps/mobile/src/hooks/useMultiplayerLobby.ts`<br>`apps/mobile/src/components/MountainArtwork.tsx` | `GameScreen` stores mutable climb physics, hop arcs, `0.75s` ice-slip timers, 3 Offline AI bot state machines, and the decoupled `activeBouldersRef` queue inside React `useRef`s driven by a single `requestAnimationFrame` loop so 60fps rendering never stalls on React re-renders or `~18Hz` Socket.IO emits. `useMultiplayerLobby` manages the typed Socket.IO lifecycle against Render (`https://way-up.onrender.com`), handling `connect_error` cleanly so Offline mode stays playable while infinite background reconnection recovers automatically from Render's ~50s cold start. | **Q: Why don't falling boulders vanish when climbing fast?**<br>Triggered rockfalls are pushed into `activeBouldersRef` with an independent `WARNING (1.0s) → FALLING` lifecycle decoupled from the camera's step window.<br><br>**Q: How do you avoid duplicate score saves?**<br>`ResultsScreen` guards `saveLocalRecord` with both a component `useRef` and a session-wide `persistedMatchKeys` `Set` keyed by `playerId:roomCode:seed:startedAt`. |
| **`[Khang]`**<br>*(continued)* | **1B. Offline-First SQLite (`WAL`), i18n & Cloud/APK Packaging**<br>`apps/mobile/src/db/sqlite.ts`<br>`apps/mobile/src/db/identityService.ts`<br>`apps/mobile/src/db/scoreService.ts`<br>`apps/mobile/src/db/preferencesService.ts`<br>`apps/mobile/src/i18n/translations.ts`<br>`apps/mobile/eas.json` • `apps/server/src/index.ts` | On boot, `sqlite.ts` opens `climb_game.db` in `WAL` mode and initializes `device_identity` (guest `UUIDv4` + nickname), `local_records` (indexed summit history), and `user_preferences` (`en`/`vi` language, sound/haptics, preferred color). For deployment, `apps/server/src/index.ts` binds `0.0.0.0:$PORT` with `/health` on Render, while `eas.json` (`preview` profile + `eas-build-post-install` workspace build hook) packages a standalone Android `.apk` (`com.hcmut.wayup`) with zero dangerous permissions. | **Q: What works with zero internet?**<br>100% of identity persistence, EN/VI preferences, 3-bot AI races, and personal-best logbook queries run locally against SQLite with zero network dependency. |
| **`[Hieu]`**<br>*(Shared PRNG Engine, Authoritative Server & Automated Testing)* | **2A. Deterministic Mulberry32 PRNG & Fair Terrain Generator**<br>`packages/shared/src/prng/mulberry32.ts`<br>`packages/shared/src/generator/obstacleGenerator.ts`<br>`packages/shared/src/types/game.ts`<br>`packages/shared/test/mulberry32.test.ts`<br>`packages/shared/test/obstacleGenerator.test.ts` | Instead of streaming large obstacle arrays over WebSockets, the server sends a single unsigned 32-bit `seed` and `MatchSettings` in `match:started`, letting every client generate the exact same 50-step (`500m`) 2-lane route locally in `< 1ms` via `Mulberry32`. `generateMountainSteps` enforces Safe-Anchor fairness—placing an opposite-lane `STATIC_LEDGE` below every `FALLING_ROCK` with `>= 9`-step spacing—verified across 300 seeds by 26 unit tests in `@climb/shared`. | **Q: Why Mulberry32 instead of `Math.random()`?**<br>JS `Math.random()` cannot be seeded; `Mulberry32` uses 32-bit integer `Math.imul` bit-mixing so Android, iOS, and Node.js produce bit-identical floats for every seed. |
| **`[Hieu]`**<br>*(continued)* | **2B. Authoritative Room Engine, Anti-Cheat & Black-Box Suite**<br>`apps/server/src/rooms/Room.ts`<br>`apps/server/src/rooms/RoomManager.ts`<br>`apps/server/src/socket/socketHandler.ts`<br>`apps/server/test/Room.test.ts` • `RoomManager.test.ts`<br>`docs/testing/blackbox-test-cases.md` • `blackbox-api.mjs` | `RoomManager` indexes 2–4 player rooms by unambiguous 4-char codes (`A–Z, 2–9` minus `0/O/1/I`), while `Room` enforces `WAITING → COUNTDOWN → PLAYING → FINISHED` transitions, unique player colors, host-only settings, and auto-host transfer on disconnect. During `PLAYING`, `applyPlayerMove` enforces a token-bucket velocity ceiling (`60m` max single step, `80m` burst, `110m/s` refill), throttles `match:state` fan-out to `20Hz` (`50ms`), waits until **all** active players finish (or `timeLimitSec` expires), and is verified by 29 server unit tests + 46 black-box test cases. | **Q: How does the server block modified clients from teleporting to `500m`?**<br>Any `player:move` packet jumping `> 60m` at once or exceeding the `80m` burst / `110m/s` sustained rate is rejected with `UPWARD_TELEPORT_REJECTED` (`Room.test.ts` & `TC-46`). |
