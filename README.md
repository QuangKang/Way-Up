# 🧗 Way Up! — 4-Player Real-Time Alpine Climbing Game

**Way Up!** is a cross-platform 2–4 player real-time vertical mountain-climbing mobile game (with a full 100% Offline AI Bot Race mode) built with **React Native 0.88 (Expo SDK 58 / React 19)**, a **Node.js + Express + Socket.IO** authoritative server, **SQLite (`expo-sqlite` WAL)** offline-first storage, and a shared **32-bit Mulberry32 PRNG** engine.

- **Live Cloud Backend (Render)**: [`https://way-up.onrender.com`](https://way-up.onrender.com)
- **Live Health Check (Wake-Up URL)**: [`https://way-up.onrender.com/health`](https://way-up.onrender.com/health)
- **Assignment 02 Documentation**:
  - [A01-to-A02 Traceability & Spec Change Log (`docs/A02_CHANGE_LOG.md`)](docs/A02_CHANGE_LOG.md)
  - [Automated, Latency, Security & Manual Test Report (`docs/A02_TEST_REPORT.md`)](docs/A02_TEST_REPORT.md)
  - [3–4 Minute Live Demo & Oral Defence Quick Sheet (`docs/A02_DEMO_SCRIPT.md`)](docs/A02_DEMO_SCRIPT.md)
  - [46 Black-Box Functional Test Cases (`docs/testing/blackbox-test-cases.md`)](docs/testing/blackbox-test-cases.md)

---

## 🏗 Architecture & Monorepo Layout

The repository is structured as a strict TypeScript **npm workspaces** monorepo (`"strict": true`, `"noUncheckedIndexedAccess": true`):

```text
.
├── packages/
│   └── shared/                 # (@climb/shared) Pure TypeScript domain models, Socket.IO contracts & PRNG
│       ├── src/prng/           # Deterministic 32-bit Mulberry32 PRNG
│       ├── src/generator/      # 500m 2-lane mountain generator, Safe-Anchor rules & hazard cycles
│       ├── src/types/          # Shared RoomState, MatchSettings, CLIMBER_COLORS & Socket.IO event types
│       └── test/               # 26 unit tests (Mulberry32 golden values & 300-seed route invariants)
│
├── apps/
│   ├── server/                 # (@climb/server) Authoritative Node.js + Express + Socket.IO backend
│   │   ├── src/rooms/          # In-memory RoomManager (4-char codes) & Room state/anti-cheat engine
│   │   ├── src/socket/         # Typed Socket.IO handlers (unique colors, host settings, 20Hz sync)
│   │   ├── src/config.ts       # Server configuration, room-code charset & token-bucket anti-cheat caps
│   │   ├── src/index.ts        # HTTP (/health, /api/rooms) + WebSocket server bound to 0.0.0.0:$PORT
│   │   └── test/               # 29 unit tests (lobby rules, fake-clock countdown, anti-cheat, rankings)
│   │
│   └── mobile/                 # (@climb/mobile) Expo SDK 58 / React Native 0.88 client (Android & iOS)
│       ├── src/components/     # Snow-capped hold artwork, HowToPlay, OfflineSetup, Settings & Logbook
│       ├── src/db/             # expo-sqlite WAL persistence (device_identity, local_records, user_preferences)
│       ├── src/haptics/        # Preference-gated expo-haptics feedback service (hapticsService.ts)
│       ├── src/hooks/          # useMultiplayerLobby (Socket.IO lifecycle & cold-start auto-recovery)
│       ├── src/i18n/           # Bilingual localization (English & Tiếng Việt)
│       ├── src/screens/        # LobbyScreen, WaitingRoomScreen, 60fps GameScreen & ResultsScreen
│       ├── src/services/       # Tactile & sound cue dispatcher (soundService.ts)
│       ├── app.json            # Expo config (com.hcmut.wayup, runtimeVersion & EAS Update u.expo.dev URL)
│       └── eas.json            # Expo EAS Build (Android .apk preview) & EAS Update channels
│
└── docs/
    ├── diagrams/               # Architecture/Deployment, Use Case, State Machine, Sequence & ERD (.drawio)
    ├── testing/                # 46 Black-Box test cases & multi-client Socket.IO test runner
    ├── A02_CHANGE_LOG.md       # A01 compliance checklist & spec change log
    ├── A02_TEST_REPORT.md      # Unit, cloud latency, security & manual test report
    └── A02_DEMO_SCRIPT.md      # Scripted live demo & "Who Explains What" oral defence sheet
```

---

## 📋 Prerequisites

- **Node.js**: `v20.x LTS` or `v22.x LTS` (tested on `v22.22.2`)
- **npm**: `v10+` (bundled with Node.js)
- **Mobile Testing (choose any)**:
  - **Prebuilt Android `.apk`** via **EAS Build** on any Android 8.0+ device *(no Expo CLI or local server needed)*,
  - **iOS / Android Expo Go (SDK 58)** via **EAS Update (`expo-updates`)** cloud OTA preview bundle pointing to Render, **OR**
  - **Expo Go (SDK 58)** over local Metro (`npx expo start`) on the same Wi-Fi network (or pointing to Render).

---

## 🚀 Quick Start (Clone, Build, Typecheck & Test)

Run these exact commands from a fresh clone—no manual config edits are required to build and pass all checks (`.npmrc` automatically enables `legacy-peer-deps=true` for the Expo SDK 58 / React 19 workspace tree):

```bash
# 1. Install all monorepo workspace dependencies
npm install

# 2. Compile @climb/shared and @climb/server to dist/
npm run build

# 3. Run strict TypeScript type-checking across all 3 workspaces
npm run typecheck

# 4. Run all 55 automated unit tests (@climb/shared + @climb/server)
npm test
```

---

## 🌐 Running the Backend & Mobile App

You can run `@climb/mobile` against **either** the live **Render cloud server** or a **local server** on your machine.

### Option A — Connect to Live Render Cloud Server (Recommended)

The backend is deployed live at **`https://way-up.onrender.com`**.

> [!IMPORTANT]
> **Render Free-Tier Cold Start (~50s)**: After 15 minutes of inactivity, Render puts free-tier containers to sleep. Before starting an Online demo, open **[`https://way-up.onrender.com/health`](https://way-up.onrender.com/health)** in a browser (wait until `{"status":"ok", ...}` appears). The mobile app also automatically reconnects in the background once the server wakes up, and **Offline Mode** works immediately at any time without waiting for the server.

To run the mobile client in Expo Go against Render:

```bash
# Create apps/mobile/.env pointing to the cloud server
# macOS / Linux:
echo "EXPO_PUBLIC_SERVER_URL=https://way-up.onrender.com" > apps/mobile/.env

# Windows PowerShell:
Set-Content -Path apps/mobile/.env -Value "EXPO_PUBLIC_SERVER_URL=https://way-up.onrender.com"

# Start Expo Metro bundler
cd apps/mobile
npx expo start -c
```

### Option B — Run `@climb/server` Locally on Your Wi-Fi LAN

1. **Start the local backend server** (listens on `0.0.0.0:3001`):
   ```bash
   # Development mode (live reload via tsx):
   npm run dev:server

   # Or production compiled mode (after npm run build):
   npm start --workspace=@climb/server
   ```
   Verify locally at `http://localhost:3001/health`.

2. **Point `apps/mobile/.env` to your computer's Wi-Fi IPv4 address** (`ipconfig` on Windows / `ipconfig getifaddr en0` on macOS):
   ```bash
   # Copy template and replace <YOUR_LAN_IP> (e.g. http://192.168.1.19:3001)
   cp apps/mobile/.env.example apps/mobile/.env
   ```
   *(Ensure your phone and computer are on the same Wi-Fi network and TCP port `3001` is allowed through your local firewall.)*

3. **Start Expo**:
   ```bash
   cd apps/mobile
   npx expo start -c
   ```

---

## 📱 Mobile Packaging & Cloud Delivery (EAS Build `.apk` & EAS Update OTA)

Both standalone Android builds and cloud OTA bundles connect directly to the live Render backend (**`https://way-up.onrender.com`**, health wake-up at [`https://way-up.onrender.com/health`](https://way-up.onrender.com/health)):

### 1. Installing & Testing the Prebuilt Android `.apk` (EAS Build)

The standalone Android `.apk` (`com.hcmut.wayup`) is preconfigured (`apps/mobile/eas.json` `preview` profile) with `EXPO_PUBLIC_SERVER_URL=https://way-up.onrender.com`:

1. Transfer or download the `.apk` file onto an Android 8.0+ phone and tap it to open.
2. If Android displays a security prompt, tap **Settings** → enable **"Allow from this source" / "Install unknown apps"** for your browser or file manager, then tap **Install**.
3. Open **Way Up!**:
   - **Offline Play**: Tap **OFFLINE**, customize your climber color, AI difficulty (`Easy` / `Medium` / `Hard`), hazards, and time limit, and play immediately—even in Airplane Mode.
   - **Online Multiplayer**: Open [`https://way-up.onrender.com/health`](https://way-up.onrender.com/health) once to wake the cloud server if idle, wait for the top-right badge to show **`ONLINE`**, then tap **ONLINE → Create Room** on Phone 1 and **ONLINE → Join Room** (4-char code) on Phone 2–4.

#### Rebuilding the `.apk` via Expo EAS Build (Optional)
```bash
cd apps/mobile
npx eas-cli build --platform android --profile preview
```
*(During cloud builds, `"eas-build-post-install"` in `apps/mobile/package.json` automatically compiles `@climb/shared` before Metro bundles the app.)*

### 2. Testing on iOS via EAS Update (`expo-updates` + Expo Go)

For iOS devices (where standalone `.ipa` distribution requires a paid Apple Developer membership), `@climb/mobile` is configured with **EAS Update (`expo-updates`)** (`apps/mobile/app.json` `updates.url`: `https://u.expo.dev/6ef53575-c3bd-463f-a8ba-8595510d660e`, `runtimeVersion` policy: `"appVersion"`, and `apps/mobile/eas.json` `development` / `preview` / `production` channels):

1. Install **Expo Go (SDK 58)** from the iOS App Store and scan the published EAS Update preview QR code / link to load the cloud-hosted JS & asset bundle directly—no local laptop or Metro server required, with full cross-platform multiplayer against Android `.apk` players on `https://way-up.onrender.com`.
2. **Publishing a new OTA bundle to the `preview` channel (Optional)**:
   ```bash
   npm run build:shared
   cd apps/mobile
   EXPO_PUBLIC_SERVER_URL=https://way-up.onrender.com npx eas-cli update --channel preview --message "Way Up preview OTA"
   ```

---

## 📜 Monorepo Scripts Reference

| Command | Workspace | Description |
| :--- | :--- | :--- |
| `npm install` | Root | Installs all workspace dependencies (`legacy-peer-deps=true` via `.npmrc`). |
| `npm run build` | Root | Compiles `@climb/shared` and `@climb/server` TypeScript into `dist/`. |
| `npm run typecheck` | Root | Runs strict `tsc --noEmit` across `@climb/shared`, `@climb/server`, and `@climb/mobile`. |
| `npm test` | Root | Runs all 55 unit tests in `@climb/shared` (26) and `@climb/server` (29). |
| `npm run dev:server` | Root | Runs `@climb/server` in watch mode on port `3001`. |
| `npm start --workspace=@climb/server` | `apps/server` | Runs compiled production server (`node dist/index.js`). |
| `npm run dev:mobile` | Root | Starts Expo Metro bundler for `@climb/mobile`. |
| `npm run clean` | Root | Removes `dist/` and `.expo/` build caches. |

---

## 🤖 AI Tools Declaration

In accordance with course academic integrity guidelines, our team declares the use of AI coding assistants (**Google Antigravity / Gemini** and **GitHub Copilot**) during the development of Assignment 01 and Assignment 02 for:
- Scaffolding boilerplate TypeScript interfaces, React Native `StyleSheet` layouts, and bilingual (`EN`/`VI`) translation dictionaries.
- Assisting in debugging Expo SDK 58 / React 19 workspace resolution, Socket.IO reconnection edge cases, and server burst-bucket validation math.
- Reviewing automated unit test coverage, black-box test scripts, and technical documentation formatting.

All architectural decisions, gameplay mechanics, PRNG fairness rules, server authority logic, and test assertions were designed, reviewed, tested on real devices/cloud infrastructure, and are fully understood by the team members.

---

## 📄 License

UNLICENSED — Academic Coursework Submission (HCMUT Mobile Development).
