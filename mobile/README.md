# StockMaster — Flutter client

Flutter port of the **supervisor portal** from the React (`client/`) front end.
It talks to the same Express + MongoDB API in `server/`; **no backend changes
were needed**.

The admin console is web-only. Admin accounts are refused at login here, and
`/admin/*` routes no longer exist — use `client/` for approvals and the admin
dashboard.

Runs on Android, iOS, Windows and web from one codebase.

## Running it

1. Start the API:

   ```bash
   cd server
   npm install
   npm run dev          # listens on :5000
   ```

2. Start the app:

   ```bash
   cd mobile
   flutter pub get
   flutter run
   ```

### Pointing at the API

The app finds the server itself — see
[`lib/core/server_config.dart`](lib/core/server_config.dart). On start-up it
takes the first address that answers `GET /api/health`:

1. `--dart-define=API_URL=…` — a compile-time pin, wins outright
2. the address saved in the app (from the **Server address** sheet)
3. `--dart-define=API_HOST=…`, then `10.0.2.2` (Android emulator),
   `localhost`, `127.0.0.1`
4. the deployed server, `https://manna-cmms.onrender.com/api`
5. a sweep of the device's own Wi-Fi subnet for port 5000, run automatically
   when everything above fails

On a phone the local addresses fail at once, so the app lands on the deployed
server; a developer running the API on their own machine still gets that one
first. The Render instance sleeps when idle and takes most of a minute to wake
(52 s measured on 29 Sep 2026), so it is given 90 seconds to answer, and so is
every request.

The hosted fallback was removed on 24 Sep 2026, when that deployment had gone
stale and was still serving pre-ERPNext code. It was redeployed and put back on
29 Sep 2026.

The login screen shows the current address at the bottom; tapping it opens a
sheet to type one in, re-run auto-detection, or jump straight back to the hosted
server. Nothing is shown while the server is reachable.

To skip discovery entirely:

```bash
flutter run --dart-define=API_URL=http://192.168.1.10:5000/api
# or just the host, with the port and /api filled in for you
flutter run --dart-define=API_HOST=192.168.1.10
```

#### On a physical phone

`localhost` and `10.0.2.2` do **not** reach your computer from a real device —
that combination is what produced "The server took too long to respond". Two
things have to be true:

- the phone and the computer are on the **same Wi-Fi** network, and
- the computer's firewall allows inbound TCP on port 5000.

  On Windows, `npm run dev` may run under
  `server/node_modules/node/bin/node.exe` rather than the system Node, so an
  existing "Node.js" firewall allowance will not apply to it. Grant the port
  (elevated PowerShell):

  ```powershell
  New-NetFirewallRule -DisplayName "StockMaster API 5000" `
    -Direction Inbound -Action Allow -Protocol TCP -LocalPort 5000 `
    -Profile Private,Public
  ```

Plain-http access is enabled for development via `usesCleartextTraffic`
(Android) and `NSAllowsLocalNetworking` (iOS). The iOS one only covers
addresses on the local network; everything else there must be https.

### Signing in

Accounts sign in with their **name** and a **4-digit PIN** — there is no email
or password. The seeder creates the accounts below without a PIN; an Admin
issues each one from **Users & PINs** in the web console before it can be used.

| Role       | Name                    |
| ---------- | ----------------------- |
| Supervisor | `Store Supervisor`      |
| Branch     | `<Room name> Branch`    |

The name is matched case-insensitively. `System Admin` is rejected with "Admin
accounts use the web console."

## Updating the tablets

The app checks a `version.json` at every launch and offers an in-place update
when a newer release is published. Setup, the publishing commands, and where
each file goes are in [../README-UPDATES.md](../README-UPDATES.md).

Both halves live on GitHub — the manifest is `update/version.json` on `main`,
read through raw.githubusercontent, and each APK is an asset on the release
tagged `v<version>`. No hosting service is involved.

One thing is still outstanding before the first real release: signing falls
back to the debug key, which will break updates the moment a build is made on
a second machine.

## iPhone and iPad (App Store)

The iOS build is made on a Mac with `sh tool/build_ipa.sh` and uploaded through
App Store Connect. What is set up, what Apple needs, and the steps are in
[../docs/app-store.md](../docs/app-store.md).

Two things differ from Android there: the App Store does the updating, so the
`version.json` check is off, and there are no phone notifications yet.

## Checks

```bash
flutter analyze     # clean
flutter test        # 49 tests
```

## How it maps to the React app

| React                                | Flutter                                          |
| ------------------------------------ | ------------------------------------------------ |
| `services/api.js` (axios + interceptors) | `core/api_client.dart` + `data/repository.dart` |
| `context/AuthContext.jsx`            | `state/auth_provider.dart`                        |
| `context/NotificationContext.jsx`    | `state/notification_provider.dart`, `core/toast.dart` |
| `App.jsx` routes + layout guards     | `router.dart` (go_router; supervisor routes only)  |
| `components/Sidebar.jsx`             | `widgets/app_shell.dart` → `AppBottomNav`         |
| `components/Navbar.jsx`              | `widgets/app_shell.dart` → app bar, gear + bell    |
| `pages/auth/Login.jsx`               | `screens/login_screen.dart`                       |
| `pages/admin/*.jsx`                  | — not ported; web console only                    |
| `pages/supervisor/*.jsx`             | `screens/supervisor/*.dart`                       |
| Tailwind slate/purple theme, `.glass-premium` | `core/palette.dart`, `core/theme.dart`, `widgets/common.dart` |

`localStorage` → `shared_preferences`; React context → `provider`;
`react-router-dom` → `go_router`.

## Deliberate differences

Everything the web client does is present. These changes were made because a
phone is not a desktop browser, or because the web version had a gap:

- **Wide tables → cards.** Every table (products, requests, issues) is a list
  of cards; modals are bottom sheets, and the sidebar is a bottom tab bar.
- **No Home screen and no drawer.** The bottom bar carries every screen the
  signed-in role can reach, so nothing is hidden behind a slide-out menu. A
  supervisor opens on the product catalog; `/supervisor/dashboard` redirects
  there for anyone holding an old link.
- **Profile and sign-out sit under Settings.** A gear in the app bar, beside
  the notification bell, opens the account card, the request tallies, the
  server address and Sign Out. `/supervisor/profile` and `/branch/profile`
  redirect to it. The bottom bar is left to the working screens.
- **Stock In / Out / Return requests are reachable.** The web client has
  complete handlers and a modal for these, but no button opens it — supervisors
  cannot raise the requests the admin console is built to approve. They are in
  the product card's overflow menu here.
- **Product details are always complete.** `/issues` populates only a few
  product fields, so the web spec sheet renders blanks. The sheet re-fetches the
  full product by id when it detects a partial record.
- **Two missing page titles filled in.** The web `getPageTitle()` had no case
  for admin `/products` or supervisor `/issues` and fell through to a generic
  label.
- **Search is debounced** by 350 ms instead of firing a request per keystroke.
- Pull-to-refresh on every list; login has a password reveal toggle.
