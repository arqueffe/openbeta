# Crux Climbing Gym Management System

A comprehensive climbing gym management platform featuring a Flutter mobile application and WordPress-based backend for route tracking, user interactions, and performance analytics.

## 🏗️ System Overview

- **Frontend**: Flutter mobile app with route visualization and cross-platform support
- **Backend**: WordPress plugin with REST API for gym management and user authentication
- **Architecture**: Clean Architecture with Provider pattern (Frontend) + WordPress REST API (Backend)

## ✨ Key Features

### 🧗‍♂️ Route Management
- Interactive climbing wall visualization
- Advanced filtering (grade, setter, wall section, color)
- Route interactions (likes, comments, ticks, projects)
- Grade proposals and safety warnings

### 👤 User Management
- WordPress cookie-based authentication
- Role-based access control (Admin, Route Setter, Member)
- Personal climbing statistics and progress tracking
- Multi-language support (English/French)

### 📊 Analytics & Performance
- Comprehensive climbing statistics
- Performance tracking (sends, attempts, flashes)
- Intelligent caching with offline capability
- Real-time updates and background sync

## 🚀 Quick Start

### Backend Setup (WordPress)
```bash
# Install WordPress and copy plugin
cp -r backend/wp-content/plugins/crux-climbing-gym /home/cruxclubxi/cruxclub.fr/wp-content/plugins/

# Activate plugin in WordPress admin
# Plugin automatically creates database schema and sample data
```

### Frontend Setup (Flutter)
```bash
cd frontend

# Install dependencies
flutter pub get

# Generate localization files
flutter pub run intl_utils:generate

# Build the web application for production
flutter build web --release --base-href "/climb/"

# Build the web application for staging
flutter build web --release --base-href "/climb_test/"

# Deploy build/web to the corresponding remote directory with SFTP
# Production: /home/cruxclubxi/cruxclub.fr/climb/
# Staging:    /home/cruxclubxi/cruxclub.fr/climb_test/
```

### Local Development

The repository pins the Flutter SDK with `mise`. From the repository root:

```bash
mise install
cd frontend
mise exec -- flutter pub get
mise exec -- flutter run -d chrome
```

The VS Code launch configuration includes **Flutter Web (Chrome)** and tasks for
dependency installation, analysis, tests, and web builds. The WordPress plugin
in `backend/` is loaded by a separate WordPress installation; this repository
does not include a WordPress runtime or database.

### Manual `climb_test` Deployment

Deploy staging directly from this checkout; **do not use a GitHub Actions
workflow**:

```bash
python3 scripts/deploy_climb_test.py
```

The command runs analysis, tests, and a release web build with the
`/climb_test/` base path, then uploads `frontend/build/web/` directly to
`/home/cruxclubxi/cruxclub.fr/climb_test/`. It reads the SFTP username from the
saved FileZilla connection and the password from the Linux system keyring,
uploads with `curl` over SFTP, and verifies both the deployed file and the
public `https://cruxclub.fr/climb_test/` endpoint.

Before using it, this Linux user must have:

- a saved FileZilla connection for `ftp.cluster027.hosting.ovh.net`;
- an SFTP password registered in the system keyring under the `host` attribute
  for that hostname; and
- its verified SSH host key in `~/.ssh/known_hosts`.

The script never prints credentials or stores them in the repository. It
overwrites uploaded files but does not delete stale remote files.

### Seasonal app appearance

In WordPress, open **Climbing Gym → App appearance**. Test (`/climb_test/`)
and production (`/climb/`) have independent selectors. Choose **Halloween**,
**Winter** or **Off (standard appearance)** and save. The secret arcade game
follows the selected theme. In Winter it becomes a gift climb with a
leaderboard (`includes/class-crux-arcade.php`); test and production scores are
kept apart, and the table is created on first use. On first installation Halloween
is enabled on test only; production stays off. Saved settings are never
re-enabled automatically.

The public, read-only `/wp-json/crux/v1/app-appearance?environment=test`
endpoint exposes only the selected theme ID, not general gym settings. Open
apps refresh it every two minutes while visible and when returning to the
foreground. Appearance is not saved in the browser, so switching it off does
not leave a stale seasonal preference. The user's light/dark preference stays
independent. Network errors are logged and leave the standard app usable.

To add another event (such as Christmas), register a `SeasonalTheme` in
`frontend/lib/themes/seasonal_theme.dart` with its light/dark `SeasonalPalette`,
localized banner text, and optional decoration builders (`artworkBuilder`,
`ambientOverlayBuilder`, `appBarDecorationBuilder`, `wallDecorationBuilder`,
`cardCornerBuilder`), then add its ID/label to `Crux_App_Appearance::themes()`.
All app bars, bottom navigation, cards, climbing wall overlays, and full-screen
ambient animations automatically adapt to the active theme. No changes to
routes, filters, or user preferences are needed. Deploy the new theme before
selecting it in WordPress; older clients ignore unsupported theme IDs.

Backend checks (PHP CLI) are available with:

```bash
php backend/tests/app_appearance_test.php
```

The leaderboard check runs inside the local WordPress stack, from `backend/`:

```bash
docker compose run --rm -v "$PWD/tests:/tmp/tests:ro" wpcli \
  eval-file /tmp/tests/arcade_integration_test.php
```

`backend/tests/auth_http_test.py` checks over HTTP that forged or expired sign-ins
are refused; its header explains how to run it.

The backend is shared by test and production. Deploy only the appearance
class and its registration in `includes/class-crux.php` for this feature,
without replacing unrelated live plugin files.

### Automated Deployment

GitHub Actions runs Flutter analysis/tests/builds and PHP syntax checks on pull
requests to `master`; pull requests never deploy. Merges to `master` deploy the
Flutter web app to `/home/cruxclubxi/cruxclub.fr/climb_test/`. There is no
WordPress staging installation, so plugin changes are checked but not
automatically deployed.

Production deployment is manual from **Actions → Production deploy**, only for
the `master` branch. Select `frontend`, `backend`, or `both`. The backend
selection uploads the WordPress plugin. Configure a
`production` GitHub Environment with required reviewers before using the
workflow; approval is required before any production upload. The production
frontend path is `/home/cruxclubxi/cruxclub.fr/climb/`, and the plugin path is
`/home/cruxclubxi/cruxclub.fr/wp-content/plugins/crux-climbing-gym/`.

Both deployment workflows use the one SFTP account over port 22 at
`ftp.cluster027.hosting.ovh.net`; they do not require separate staging and
production credentials. Add repository Actions secrets `FTP_USERNAME` and
`FTP_PASSWORD`. Also add the public, verified OpenSSH host-key entry as the
repository Actions variable `FTP_KNOWN_HOSTS`. Verify the host-key fingerprint
against OVH or the fingerprint confirmed by FileZilla before adding it. Password
authentication stays inside the encrypted SFTP/SSH connection, and strict
host-key checking prevents connecting to an impersonated server. The staging
workflow uploads only to `climb_test`; the manually approved production
workflow uploads to the live frontend and/or WordPress plugin.

Restrict both Environments to deployments from `master`. Configure the
`production` Environment with required reviewers and prevent self-review before
the first production release. Credentials are environment-scoped, so they are
unavailable to validation jobs and are not configured as repository-wide
secrets. The account must have write permission to its destination directories.
Uploads overwrite matching files but do not delete remote files. Plugin
deployment updates the live plugin directly; no WordPress restart is performed.
To roll back, revert the deployed change on `master`, then run the production
workflow again. Existing Flutter analyzer warnings and informational lints are
reported but non-fatal; analyzer errors, failing tests, failed builds, or PHP
syntax errors block deployment.

## 📁 Project Structure

```
topo_app/
├── backend/                    # WordPress backend
│   ├── wp-content/plugins/     # Main plugin directory
│   │   └── crux-climbing-gym/  # Plugin files and admin interface
│   └── requirements.txt        # Dependencies
├── frontend/                   # Flutter mobile app
│   ├── lib/                    # Application source code
│   │   ├── models/            # Data models
│   │   ├── providers/         # State management
│   │   ├── screens/           # UI screens
│   │   ├── services/          # API and data services
│   │   └── widgets/           # Reusable UI components
│   └── assets/                # Static assets and 3D models
└── README.md                  # This file
```

## 🛠️ Technology Stack

### Frontend
- **Flutter 3.0+** - Cross-platform mobile framework
- **Provider** - State management
- **HTTP** - API communication with intelligent caching

### Backend
- **WordPress 5.0+** - Content management system
- **PHP 7.4+** - Server-side logic
- **MySQL/MariaDB** - Database
- **WordPress REST API** - Backend API endpoints

## 📚 API Overview

Base URL: `/wp-json/crux/v1/`

### Core Endpoints
- `GET /routes` - Retrieve climbing routes with filtering
- `POST /routes/{id}/ticks` - Mark route completion
- `GET /user/stats` - Get user climbing statistics
- `GET /auth/me` - Current user authentication status

## 🔒 Authentication & Roles

- **Authentication**: WordPress cookie-based system
- **Admin**: Full system management access
- **Route Setter**: Route creation and editing
- **Member**: Route interaction and personal tracking

## 🌍 Internationalization

- English (primary)
- French (secondary)
- Extensible localization system

## 📱 Platform Support

- **Web**: Primary deployment target
- **Android**: Mobile app via Flutter
- **iOS**: Mobile app via Flutter (macOS required for development)

## 🔧 Development

### Prerequisites
- Flutter SDK ≥3.0.0
- WordPress 5.0+
- PHP 7.4+ with MySQL/MariaDB

### Documentation
- [Frontend Documentation](frontend/README.md) - Detailed Flutter app architecture
- [Backend Documentation](backend/README.md) - WordPress plugin implementation

## 📄 License

See [LICENSE](LICENSE) file for details.

---

**Version**: 0.11.2
**Architecture**: Flutter + WordPress  
**Platform**: Cross-platform mobile with web backend
