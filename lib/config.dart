// API base URL.
// Local default = XAMPP. Override at build time with:
//   flutter build web --dart-define=API_URL=https://your-server.com/corn-farm/api
// Android emulator: http://10.0.2.2/corn-farm/api
// Real phone (same Wi-Fi): http://<your-mac-ip>/corn-farm/api
const String apiBaseUrl = String.fromEnvironment(
  'API_URL',
  defaultValue: 'http://127.0.0.1/corn-farm/api',
);
