# E-Waste Collection

Flutter client for the E-Waste Collection app. Application data and authentication are served by the Node.js API in `backend/`; database credentials are never included in the Flutter app.

## Local setup

Prerequisites: Flutter and Node.js 22.13 or newer. The backend uses SQLite, so MySQL installation and startup are not required. On first start, it creates `backend/data/ewaste.sqlite`, builds the schema, and seeds the waste categories.

On this laptop, the existing administrator account and database records have already been imported.

From the project root (`C:\flutter\flutter_application_1`), start the API with:

```powershell
npm.cmd --prefix .\backend start
```

For a fresh setup, copy the environment template with `Copy-Item .\backend\.env.example .\backend\.env`, then run `npm.cmd --prefix .\backend install` and set a unique `JWT_SECRET` of at least 32 characters in `backend\.env`. Do not commit `.env`. To create the first administrator, also set `ADMIN_NAME`, `ADMIN_EMAIL`, `ADMIN_PHONE`, and `ADMIN_PASSWORD`, then run `npm.cmd --prefix .\backend run create-admin`. Remove `ADMIN_PASSWORD` from `.env` afterward. There are no built-in demo accounts or default passwords. New customer accounts are created through Register.

Existing MySQL data can be imported once with `npm.cmd --prefix .\backend run migrate:mysql-to-sqlite`, while the old MySQL server is running and its connection settings remain in `.env`. This migration utility is not needed for normal app use.

Run Flutter against the API:

   ```powershell
   # Android emulator: 10.0.2.2 points to the host computer.
   flutter run --dart-define=API_BASE_URL=http://10.0.2.2:3000/api
   ```

   For a physical phone on the same Wi-Fi, use the Windows PC's LAN IPv4 address instead, for example `http://192.168.1.20:3000/api`. Find the address with `ipconfig`, allow inbound TCP port 3000 in Windows Firewall, and ensure the phone can reach the PC. The API listens on all interfaces for local development.

   For a USB-connected Android phone, USB forwarding avoids Wi-Fi and firewall configuration:

   ```powershell
   & "$env:LOCALAPPDATA\Android\Sdk\platform-tools\adb.exe" reverse tcp:3000 tcp:3000
   flutter run -d <device-id> --dart-define=API_BASE_URL=http://127.0.0.1:3000/api
   ```

   For Flutter Windows desktop, use `flutter run --dart-define=API_BASE_URL=http://127.0.0.1:3000/api`.

## Production and password reset

Use an HTTPS reverse proxy and set `API_BASE_URL` to the public HTTPS API URL. Disable Android cleartext traffic in `android/app/src/main/AndroidManifest.xml` for production builds. Set `NODE_ENV=production` and `CORS_ORIGINS` to the exact trusted web app origins. Keep database and JWT secrets on the server only.

Forgot-password emails require `SMTP_HOST`, `SMTP_PORT`, `SMTP_USER`, `SMTP_PASSWORD`, and `SMTP_FROM` in the backend environment. Reset codes expire after ten minutes and are stored hashed. Without SMTP configuration, the API reports that password reset is unavailable rather than pretending an email was sent.

## Database

`backend/database/schema.sql` creates the relational schema for accounts, categories, pickup requests, notifications, recycling history, saved addresses, and password-reset codes. The API scopes customer records to the signed-in account; administrator-only operations include managing accounts/categories and processing pickup requests. Passwords are hashed with bcrypt and API sessions use expiring signed tokens.
