# Assignment 02 — Test, Latency & Security Audit Report (`Way Up!`)

This report documents the automated build/typecheck/unit test execution, black-box API suite summary, live Render cloud latency verification (`https://way-up.onrender.com`), UI state & security hygiene audit, and the A01-mapped on-device manual test checklist (Rubric Criteria **2.3, 2.4, 2.5, 2.6**).

---

## 1. Automated Build, Typecheck & Unit Test Results

Executed from the monorepo root via `npm run build && npm run typecheck && npm test` on Node.js `v22.22.2`:

| Check / Suite | Command | Scope | Tests | Passed | Failed | Duration | Status |
| :--- | :--- | :--- | :---: | :---: | :---: | :---: | :---: |
| **Monorepo Build** | `npm run build` | `@climb/shared` + `@climb/server` (`tsc`) | — | — | 0 | ~2.1 s | ✅ **PASS** |
| **Strict Typecheck** | `npm run typecheck` | `@climb/shared`, `@climb/server`, `@climb/mobile` (`strict: true`, `noUncheckedIndexedAccess: true`) | — | — | 0 | ~4.8 s | ✅ **PASS** |
| **Shared Engine Unit Tests** | `npm run test --workspace=@climb/shared` | `mulberry32.test.ts` (10) + `obstacleGenerator.test.ts` (16, across 300 seeds) | 26 | 26 | 0 | `1,406.5 ms` | ✅ **PASS** |
| **Server Room & Anti-Cheat Unit Tests** | `npm run test --workspace=@climb/server` | `Room.test.ts` (19, fake-clock countdown/anti-cheat/rankings) + `RoomManager.test.ts` (10, 200-code uniqueness/capacity) | 29 | 29 | 0 | `760.9 ms` | ✅ **PASS** |
| **Total Unit Tests** | `npm test` | **All Automated Unit Test Suites** | **55** | **55** | **0** | **`2,167.4 ms`** | ✅ **100% PASS** |

### Black-Box Socket.IO API Suite Summary ([`docs/testing/blackbox-test-cases.md`](testing/blackbox-test-cases.md))
- **Total Functional Test Cases (`TC-01` – `TC-46`)**: **46** cases designed using Equivalence Partitioning (`EP`), Boundary Value Analysis (`BVA`), Decision Tables (`DT`), and State Transitions (`ST`).
- **Automated Socket.IO Multi-Client Harness ([`docs/testing/blackbox-api.mjs`](testing/blackbox-api.mjs))**: **41 / 41** server/protocol cases verified (`28 Pass`, `13 Pass (API)`, `0 Fail`), with the remaining **5 physical touch/SQLite cases** (`TC-07`, `TC-35`–`TC-38`) incorporated into Section 4 below for on-device verification.

---

## 2. Live Cloud Backend Verification (`https://way-up.onrender.com`)

Live benchmark executed on **2026-12-03T15:46:51Z** from client to the production Render instance (`https://way-up.onrender.com`):

### 2.1 HTTP `/health` Endpoint Latency (5 Warm Pings)
Response payload: `{"status":"ok","uptime":861.71,"stats":{"activeRooms":0,"activePlayers":0}}` (HTTP `200 OK`)

| Ping # | HTTP Status | Round-Trip Time (RTT) |
| :---: | :---: | :---: |
| 1 | `200 OK` | `572.27 ms` |
| 2 | `200 OK` | `191.92 ms` |
| 3 | `200 OK` | `103.52 ms` |
| 4 | `200 OK` | `415.06 ms` |
| 5 | `200 OK` | `103.76 ms` |
| **Summary** | **5 / 5 `200 OK`** | **Min: `103.52 ms` • Median: `191.92 ms` • Mean: `277.31 ms`** |

### 2.2 Live Socket.IO Room Create / Join Round-Trip Latency

| Operation | Measured Latency | Result |
| :--- | :---: | :---: |
| Host WebSocket Handshake (`connect`) | `2,348.81 ms` | ✅ Connected |
| Guest WebSocket Handshake (`connect`) | `1,314.32 ms` | ✅ Connected |
| Host `JOIN_ROOM` (Create Room `N7MF`) ACK RTT | `199.73 ms` | ✅ Room Created |
| Guest `JOIN_ROOM` (Join Room `N7MF`) ACK RTT | `788.05 ms` | ✅ Joined (`2/4`) |
| Host `ROOM_UPDATED` (`PLAYER_JOINED`) Fan-Out Sync | `784.16 ms` | ✅ Roster Synced |
| Room Cleanup (`room:leave` × 2) | `< 200 ms` | ✅ Room Disposed |

> [!NOTE]
> Render's free tier spins down after 15 minutes of inactivity (~45–55s cold wake-up on the very first request). `useMultiplayerLobby.ts` is configured with infinite background auto-reconnection (`reconnectionAttempts: Infinity`, `timeout: 20000`) so the mobile client transitions seamlessly from `OFFLINE` to `ONLINE` once the container wakes up.

---

## 3. UI States, Error Handling & Security Audit (Criteria 2.3, 2.4, 2.6)

### 3.1 UI States & Graceful Error Handling Audit
- **Loading States**:
  - Startup SQLite migration & identity load displays a dedicated `WAY UP!` mountain splash screen (`App.tsx`).
  - Top-right connection badge reflects live socket states (`CONNECTING`, `ONLINE`, `IN LOBBY`, `OFFLINE`).
  - Summit Logbook modal (`OfflineRecordsView.tsx`) displays localized loading text (`Loading summit records...`) while querying SQLite.
- **Empty States**:
  - Summit Logbook displays a trophy emblem + guidance message (`No ascents recorded yet`) when `local_records` has 0 rows.
  - Waiting Room displays dashed `Open Slot #N — Share <CODE>` placeholders for unfilled seats (`WaitingRoomScreen.tsx`).
- **Error & Network-Loss Handling**:
  - **Server Unreachable / Cold Start**: `connect_error` transitions connection state cleanly to `DISCONNECTED` (`OFFLINE`), disabling Online `Create Room` / `Join Room` buttons with an inline hint while keeping **Offline Mode** 100% playable; background auto-reconnection restores `ONLINE` automatically when the server comes up.
  - **Invalid Room Code / Full Room / In-Progress Match**: Displays localized/clear inline red alert boxes right inside the Join Room modal (`Room code not found...`, `This room is already full (4/4 climbers).`, `Match is already in progress...`) without crashing or losing input focus.
  - **Empty Nickname**: Rejects blank/whitespace-only names inline (`Nickname cannot be empty`) and preserves the existing SQLite nickname.
  - **SQLite Read Failure**: `OfflineRecordsView.tsx` catches query errors and renders an explicit error message with a **Retry** button.
  - **Mid-Countdown / Mid-Match Disconnects**: Leaving during `3–2–1` aborts countdown back to `WAITING`; Host leaving promotes the next climber automatically; a climber disconnecting while all remaining climbers are at `500m` immediately finalizes `ALL_FINISHED`.

### 3.2 Security & Permissions Audit
- **Secrets & Tracked Files Scan**: Automated scan across all source, config, and documentation files confirmed **zero** committed API keys, private keys, tokens, or signing keystores (`.keystore`, `.jks`, `.p12`, `.pfx`, `.pem`).
- **Environment Hygiene**: Root `.gitignore` excludes `.env`, `*.env`, `*.db`, `*.apk`, `*.aab`, and `*.keystore`/`*.jks`, while tracking only `apps/mobile/.env.example` (`EXPO_PUBLIC_SERVER_URL=http://<YOUR_LAN_IP>:3001`).
- **Least-Privilege Android Manifest (`apps/mobile/app.json`)**: Requests **zero** dangerous Android permissions (no camera, microphone, fine/coarse location, contacts, or external storage permissions); uses only standard network socket access and app-sandboxed `expo-sqlite` + vibration (`expo-haptics`).
- **Server-Side Authority (`apps/server/src/rooms/Room.ts`)**: Enforces host-only start/settings mutations, unique color ownership, finite coordinate validation, and token-bucket upward velocity caps (`60m` max step, `80m` burst, `110m/s` sustained) to block spoofed client packets.

---

## 4. Manual On-Device Test Checklist (Mapped to A01 Acceptance Criteria)

*Pre-mapped to A01 Use Cases (`UC-01`–`UC-05`), Acceptance Criteria (`AC-01`–`AC-12`), and the 5 physical device cases (`TC-07`, `TC-35`–`TC-38`). Ready for final physical phone sign-off:*

| Test ID | Mapped Spec ID | Scenario | Step-by-Step Procedure | Expected Result | Result (Pass/Fail) |
| :--- | :---: | :--- | :--- | :--- | :---: |
| **MT-01** | `AC-12` | **Standalone Android `.apk` Install & Launch** | Copy the EAS-built `.apk` to an Android phone, allow *"Install unknown apps"* if prompted, install, and open **Way Up!**. | App installs cleanly with mountain icon, launches into dark-mode Home screen without Metro/Expo Go, and auto-generates `Climber_XXXX` profile. | `[ ] Pass  [ ] Fail` |
| **MT-02** | `AC-01` / `UC-01` (`TC-07`) | **Nickname Edit & SQLite Persistence** | Tap top-left name pill (`✎`), enter `Minh`, tap `Save`. Force-close the app from Android recents and reopen. | Top pill updates immediately to `Minh`; after force-close and relaunch, `Minh` is restored from SQLite `device_identity`. | `[ ] Pass  [ ] Fail` |
| **MT-03** | `AC-11` | **EN / VI Language & Settings Persistence** | Tap right-edge `⚙️` Settings button → switch to `Tiếng Việt`, toggle Haptics `OFF` → `ON`, close modal, restart app. | All Home buttons, modals, and badges switch to Vietnamese (`CHƠI MẠNG`, `CHƠI ĐƠN`, `Cài đặt`) and remain `Tiếng Việt` after restart. | `[ ] Pass  [ ] Fail` |
| **MT-04** | `AC-08` / `AC-10` (`UC-04`) | **Offline AI Race Setup & Airplane-Mode Play** | Enable Airplane Mode (Wi-Fi & mobile data OFF). Tap `OFFLINE`, pick a climber color, set AI `Medium`, Boulders `ON`, Ice `ON`, Time `3m`, tap `Start Climb`. | Connection pill shows `OFFLINE`, `3–2–1` countdown runs locally, and `GameScreen` launches smoothly with 3 colored AI rival ghosts (`FrostBot`, `CragHopper`, `PeakRunner`). | `[ ] Pass  [ ] Fail` |
| **MT-05** | `AC-05` (`TC-35`, `TC-36`) | **2-Lane Tap Climbing & Wrong-Tap Slip** | In `GameScreen`, tap `◀ LEFT` or `RIGHT ▶` matching the bobbing next-hold arrow (`5` times), then deliberately tap the wrong side once. | Valid taps hop smoothly `+10m` per hold; wrong tap shows `MISSED HOLD! -20m` toast, vibrates, and slides climber down `2` holds (`-20m`, clamped `>= 0m`). | `[ ] Pass  [ ] Fail` |
| **MT-06** | `AC-05` (`TC-37`) | **Icy Slippery Hold `0.75s` Grip Timer** | Land on a narrower cyan snow-capped Icy Hold (`SLIPPERY_LEDGE`) and stand still without tapping for `~0.8s`. | Grip progress bar fills yellow → red; at `0.75s`, `🧊 ICY SLIP! -20m` fires and climber slides down `2` holds while the icy hold itself stays intact. | `[ ] Pass  [ ] Fail` |
| **MT-07** | `AC-05` (`TC-38`) | **Non-Canceling Falling Boulder Collision & Dodge** | Trigger `⚠ ROCKFALL` in a lane: (a) stay in the opposite lane as the boulder rolls past; (b) stand in the boulder's lane when it crosses your height. | (a) Boulder rolls continuously from top to bottom without canceling and misses climber safely; (b) same-lane contact stuns climber (`0.45s`) and knocks down `3` holds (`-30m`). | `[ ] Pass  [ ] Fail` |
| **MT-08** | `AC-07` / `AC-09` (`UC-05`) | **Summit Waiting Overlay & Single-Save SQLite Logbook** | Reach `500m` in Offline mode, observe `Summit Reached!` overlay (`X / 4 finished`), let bots finish (or tap `Skip Wait`), view `ResultsScreen`, then check `🏆` Logbook on Home screen. | Climb time locks at `500m`, `✓ Personal Record Saved` appears once on `ResultsScreen`, and `🏆` Logbook lists the run once with exact height, points, and elapsed time. | `[ ] Pass  [ ] Fail` |
| **MT-09** | `AC-02` / `AC-03` (`UC-02`) | **Online 2-Phone Room Create, Join & Guardrails** | Re-enable Wi-Fi (wake `https://way-up.onrender.com/health` first). Phone A taps `ONLINE` → `Create Room` (verify Start is disabled at `1/4`). Phone B taps `ONLINE` → `Join Room` → enters Phone A's 4-char code. | Phone A's Start button stays disabled at `1/4`; once Phone B joins (`2/4`), both phones see each other live. Tapping colors locks taken swatches (`🔒`). | `[ ] Pass  [ ] Fail` |
| **MT-10** | `AC-03` / `AC-10` | **Host Match Settings & 2–3 Player Start Confirmation** | Phone A (Host) toggles Time Limit to `2m` (verify Phone B sees `2m` read-only). Phone B taps `Ready Up!`. Phone A taps `Start Match (2/4)`. | Confirmation popup *"Not enough players (2/4). Still want to start?"* appears on Phone A; tapping `Start Anyway` starts synchronized `3–2–1` on both phones. | `[ ] Pass  [ ] Fail` |
| **MT-11** | `AC-04` / `AC-06` / `AC-07` (`UC-03`) | **Live 2-Phone Multiplayer Ghost Sync & Podium** | Both phones climb simultaneously to `500m` (Phone A finishes ~5s ahead of Phone B). After results, tap `Play Again (Rematch)`. | Both phones see identical holds/hazards and smooth live rival ghosts + altitude rail dots; Phone A waits at `500m` (`1 / 2 finished`) until Phone B finishes; both see identical ranked elapsed climb times and return to `WAITING` on Rematch. | `[ ] Pass  [ ] Fail` |
| **MT-12** | `AC-03` (`TC-14`) | **Invalid Room Code Error Handling** | Tap `ONLINE` → `Join Room`, enter `0000`, and tap `Join`. | Inline red alert displays `"Room code not found. Double-check the 4-character code."` inside the modal; app does not crash or freeze. | `[ ] Pass  [ ] Fail` |
| **MT-13** | `AC-06` (`TC-16`) | **Mid-Session Wi-Fi Loss Graceful Recovery** | While on Waiting Room, toggle Wi-Fi OFF on Phone B, observe UI, then toggle Wi-Fi back ON. | Phone B exits room cleanly to Home screen with `OFFLINE` status badge (Offline mode still works); when Wi-Fi returns, badge automatically reconnects to `ONLINE`. | `[ ] Pass  [ ] Fail` |
| **MT-14** | Criterion `2.3` | **Screen-Size Responsiveness & Hidden Dev Inspector** | Inspect Home, Modals, Waiting Room, and `GameScreen` across two different phone aspect ratios; long-press `WAY UP!` title for `1.2s`. | No clipped buttons, overlapping text, or notch collisions; `1.2s` long-press opens the hidden Client Inspector modal showing Guest `UUIDv4`, Server URL, Socket state, and SQLite record count. | `[ ] Pass  [ ] Fail` |
