# AI PDF Chatbot

A Flutter client for a FastAPI backend that uses Gemini to answer questions about uploaded PDFs or carry on a general chat.

## Backend setup

In the backend checkout, use Python 3.14 and run these PowerShell commands:

```powershell
py -3.14 -m venv .venv
.\.venv\Scripts\python.exe -m pip install -r requirements.txt
Copy-Item .env.example .env
```

If you already have a backend `.env`, keep it and skip the copy. Set `GEMINI_API_KEY` in that local file, then start the server:

```powershell
.\.venv\Scripts\python.exe -m uvicorn app.main:app --host 127.0.0.1 --port 8000
```

The health endpoint is `http://127.0.0.1:8000/api/v1/health` and the API docs are at `http://127.0.0.1:8000/docs`. The Gemini key belongs in the backend environment only.

## Flutter setup

In the frontend checkout, use Flutter with Dart 3.13.5 or later within Dart 3:

```powershell
flutter pub get
flutter analyze
```

With the backend running, use `flutter run -d windows` for Windows or `flutter run -d <device-id>` for an Android emulator. Run `flutter devices` to find the device ID. Windows uses `127.0.0.1:8000` and the Android emulator uses `10.0.2.2:8000` by default.

For Flutter web, start the development proxy from the frontend checkout in a separate terminal with Node.js:

```powershell
node dev_web_proxy.mjs
```

Then start the web app on the proxy's allowlisted port:

```powershell
flutter run -d chrome --web-port=56855 --dart-define=API_BASE_URL=http://127.0.0.1:8001/api/v1
```

Use `--dart-define=API_BASE_URL=...` to configure a different public API endpoint. Values passed to the Flutter build can be read from the client. Keep API keys and other credentials on the server.
