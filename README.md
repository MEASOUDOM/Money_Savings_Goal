# Money Savings Goal (Flutter)

Flutter mobile app for managing saving goals with a FastAPI + MySQL backend.

## Features
- Create, view, and reorder saving goals.
- Edit goal name, amount, note, currency, and image.
- Goal detail screen with progress, records, and target date.
- Add saving and withdraw transactions.
- Transfer between goals.
- Settings screen UI.

## Tech Stack
- Flutter (Dart)
- GetX (`get`) for state management/navigation
- HTTP client (`http`)
- FastAPI backend (separate project)
- MySQL

## Project Structure
```text
lib/
  config/
    api_config.dart
  controllers/
    dashboard_controller.dart
    goal_detail_controller.dart
  models/
    currency.dart
    goal.dart
    goal_transaction.dart
  screens/
    welcome_screen.dart
    dashboard_screen.dart
    goal_detail_screen.dart
    settings_screen.dart
  services/
    api_service.dart
  widgets/
    create_goal_dialog.dart
    edit_goal_dialog.dart
    add_money_dialog.dart
    target_date_dialog.dart
```

## Prerequisites
- Flutter SDK (3.x)
- Android Studio / emulator or physical Android device
- Running backend API on port `8000`

## 1) Configure API URL
Edit `lib/config/api_config.dart`:

```dart
class ApiConfig {
  // Android emulator
  static const String baseUrl = "http://10.0.2.2:8000";

  // Real phone (same Wi-Fi as backend)
  // static const String baseUrl = "http://<YOUR_PC_IP>:8000";
}
```

## 2) Run Backend (FastAPI)
This Flutter app expects a separate backend project.

Example backend location used in development:
- `C:\xampp\htdocs\Money_Savings_Goal`

Run backend (PowerShell):
```powershell
cd C:\xampp\htdocs\Money_Savings_Goal
python -m pip install -r requirements.txt
python -m uvicorn main:app --reload --host 0.0.0.0 --port 8000
```

Check API:
- `http://127.0.0.1:8000/api/health`
- `http://127.0.0.1:8000/docs`

## 3) Run Flutter App
```powershell
cd c:\flut\Savings_Goal\flutter_application_1
flutter pub get
flutter run
```

## API Endpoints Used
- `GET /api/currencies`
- `GET /api/goals`
- `POST /api/goals`
- `GET /api/goals/{goal_id}`
- `PUT /api/goals/{goal_id}`
- `PATCH /api/goals/{goal_id}`
- `GET /api/goals/{goal_id}/transactions`
- `POST /api/goals/{goal_id}/saving`
- `POST /api/goals/{goal_id}/withdraw`
- `POST /api/transfer`

## Notes
- Dashboard long-press `Delete` is local UI removal in current app flow (not hard delete from DB).
- Goal image currently stores local file path.
- Settings screen is mostly UI behavior right now (no full persistence yet).

## Troubleshooting
- `Method Not Allowed` on edit:
  - Ensure backend has `PUT/PATCH /api/goals/{goal_id}` implemented and server restarted.
- Data not loading:
  - Verify `baseUrl` in `lib/config/api_config.dart`.
  - For emulator, use `10.0.2.2` (not `localhost`).
- Device cannot reach backend:
  - Use PC LAN IP in `baseUrl`.
  - Ensure firewall allows port `8000`.

## Useful Commands
```powershell
flutter analyze
flutter test
```
