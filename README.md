# 🛡️ EduGuard — School Security & Attendance Management System

<div align="center">

![EduGuard Banner](https://img.shields.io/badge/EduGuard-School%20Security%20%26%20Attendance-00D4AA?style=for-the-badge&logo=shield&logoColor=white)

[![Flutter](https://img.shields.io/badge/Flutter-3.44.1-02569B?style=flat-square&logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.2.0-0175C2?style=flat-square&logo=dart&logoColor=white)](https://dart.dev)
[![Node.js](https://img.shields.io/badge/Node.js-Express-339933?style=flat-square&logo=nodedotjs&logoColor=white)](https://nodejs.org)
[![MySQL](https://img.shields.io/badge/MySQL-8.0-4479A1?style=flat-square&logo=mysql&logoColor=white)](https://mysql.com)
[![Firebase](https://img.shields.io/badge/Firebase-FCM-FFCA28?style=flat-square&logo=firebase&logoColor=black)](https://firebase.google.com)
[![License](https://img.shields.io/badge/License-MIT-green?style=flat-square)](LICENSE)

**A production-ready, real-time school security and attendance management system powered by RFID technology.**

[Features](#-features) • [Architecture](#-architecture) • [Screenshots](#-screens) • [Installation](#-installation) • [API](#-api-overview) • [Hardware](#-hardware-setup) • [Roadmap](#-roadmap)

</div>

---

## 📋 Table of Contents

- [Project Overview](#-project-overview)
- [Problem Statement](#-problem-statement)
- [Features](#-features)
- [Tech Stack](#-tech-stack)
- [System Architecture](#-architecture)
- [Flutter App Structure](#-flutter-app-structure)
- [Database Design](#-database-design)
- [API Overview](#-api-overview)
- [Hardware Setup](#-hardware-setup)
- [Installation & Setup](#-installation)
- [Environment Variables](#-environment-variables)
- [User Roles](#-user-roles)
- [Screens & Modules](#-screens--modules)
- [Security Features](#-security-features)
- [Push Notifications](#-push-notifications)
- [Real-Time Flow](#-real-time-flow)
- [Roadmap](#-roadmap)
- [Contributing](#-contributing)
- [License](#-license)

---

## 🎯 Project Overview

**EduGuard** is a comprehensive, production-grade school security and attendance management system that uses **RFID (Radio Frequency Identification)** technology to automate student attendance tracking and enhance campus security.

Students are issued **RFID cards**. When they tap their card on an **ESP32 + RC522 RFID reader** installed at school gates, the system:
1. Instantly records their entry/exit in a **MySQL database** via a **Node.js REST API**
2. Broadcasts the scan in **real-time via WebSocket** to connected admin/teacher screens
3. Sends a **push notification (FCM)** to parents within seconds

The Flutter mobile app serves **4 distinct user roles** — Admin, Teacher, Parent, and Student — each with a dedicated dashboard, role-appropriate data views, and tailored notification settings.

---

## 🚨 Problem Statement

Traditional school attendance systems are:
- **Manual and error-prone** — paper registers or manual spreadsheets
- **Not real-time** — parents find out about absences hours later or not at all
- **Security blind spots** — no automated alert when an unknown person enters
- **No audit trail** — impossible to know exact entry/exit times
- **Time-consuming for teachers** — 5–10 minutes per class lost to roll calls

**EduGuard solves all of this** with sub-second RFID scanning, live WebSocket feeds, automated parent alerts, and a complete audit log — reducing attendance management time by **over 90%**.

---

## ✨ Features

### 🔐 Authentication & Security
- Role-based login (Admin / Teacher / Parent / Student)
- JWT access + refresh token authentication
- Biometric login (fingerprint / face unlock)
- 6-digit OTP password reset with 5-minute expiry
- Auto token refresh via Dio interceptor

### 📡 Real-Time RFID Attendance
- Sub-second card scan → database write → WebSocket broadcast
- Live feed screen updates instantly as students enter/exit
- Unknown card detection with instant security alert
- Entry and exit time tracking with gate-level granularity
- Manual attendance override by teachers

### 👨‍👩‍👧 Multi-Role Portals
| Role | Key Features |
|------|-------------|
| **Admin** | Full system control, student/teacher management, device registry, reports, security |
| **Teacher** | Class roster, attendance marking, student profiles |
| **Parent** | Child live status, entry/exit history, push notification settings |
| **Student** | Own attendance record, RFID card status |

### 📊 Reports & Analytics
- Daily / weekly / monthly attendance charts (pure Flutter, no external chart libraries)
- Per-class attendance breakdown with progress bars
- Export to CSV and PDF
- Below-threshold student alerts (configurable %)

### 🔔 Push Notifications (FCM)
- Entry / Exit alerts to parents
- Unknown card security alert to admin
- Daily attendance summary
- Device offline alert
- Configurable per-alert-type toggles

### 🛡️ Security Module
- Emergency campus lockdown toggle (disables all gates)
- Unknown RFID card alert with UID logging
- Full audit log (every admin action timestamped)
- Card deactivation/replacement

### 📱 Device Management
- ESP32 device registry (name, gate, IP, firmware version)
- Online/offline status monitoring with last-ping display
- Add new devices without code changes

---

## 🛠 Tech Stack

| Layer | Technology |
|-------|-----------|
| **Frontend** | Flutter 3.44.1 (Android & iOS) |
| **Language** | Dart 3.2 |
| **State Management** | flutter_bloc 8.x (BLoC pattern) |
| **Navigation** | go_router 14.x |
| **DI** | get_it |
| **Backend** | Node.js + Express.js |
| **Database** | MySQL 8.0 |
| **Real-Time** | Socket.IO (WebSocket) |
| **Authentication** | JWT (access + refresh tokens) |
| **Push Notifications** | Firebase Cloud Messaging (FCM) |
| **HTTP Client** | Dio (with interceptors) |
| **Hardware** | ESP32 + RC522 RFID Reader |
| **Local Storage** | flutter_secure_storage + SharedPreferences |

---

## 🏗️ Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                     FLUTTER APP (Client)                     │
│                                                             │
│  Presentation Layer (Screens + Widgets)                     │
│         ↕ BLoC Events / States                              │
│  Business Logic Layer (BLoC / Cubit)                        │
│         ↕ Repository Pattern                                │
│  Data Layer (Remote API + Local Cache)                      │
│         ↕ Dio HTTP + WebSocket                              │
└────────────────────────┬────────────────────────────────────┘
                         │ REST API + Socket.IO
┌────────────────────────▼────────────────────────────────────┐
│                  NODE.JS + EXPRESS SERVER                    │
│                                                             │
│  Routes → Controllers → Services → MySQL                    │
│  JWT Middleware → Role Guards                               │
│  Socket.IO → Broadcasts to all connected clients           │
│  FCM → Push notifications to parents                        │
└────────────────────────┬────────────────────────────────────┘
                         │ MySQL Queries
┌────────────────────────▼────────────────────────────────────┐
│                      MySQL Database                          │
│  users · students · rfid_cards · attendance_logs            │
│  devices · notifications · audit_logs                        │
└─────────────────────────────────────────────────────────────┘

               ESP32 + RC522 RFID Reader
                         │ HTTP POST (WiFi)
                         ▼
               Node.js /api/attendance/scan
```

### Real-Time RFID Flow

```
Student taps card
      ↓
ESP32 reads UID → POST /api/attendance/scan
      ↓
Node.js validates card → writes to MySQL
      ↓
Socket.IO emits 'rfid_scan' event
      ↓
Flutter WebSocketService receives event
      ↓
AttendanceBloc.add(LiveScanReceived)
      ↓
UI updates live feed instantly
      ↓
FCM push → Parent's phone: "Aisha entered at 7:52 AM"
```

---

## 📁 Flutter App Structure

```
lib/
├── main.dart                          # Entry point
├── app.dart                           # MaterialApp.router + BlocProviders
│
├── core/
│   ├── constants/app_constants.dart   # API endpoints, route names
│   ├── di/injection.dart              # get_it DI setup
│   ├── network/dio_client.dart        # Dio + JWT interceptor
│   ├── router/app_router.dart         # GoRouter with auth guards
│   ├── theme/
│   │   ├── app_colors.dart
│   │   ├── app_text_styles.dart
│   │   └── app_theme.dart
│   └── utils/
│
├── features/
│   ├── auth/                          # Login, OTP, Reset Password
│   ├── dashboard/                     # Role-based dashboards
│   ├── students/                      # Student CRUD + RFID assign
│   ├── attendance/                    # Live feed + daily log
│   ├── notifications/                 # FCM + settings
│   ├── reports/                       # Charts + export
│   ├── security/                      # Lockdown + audit log
│   ├── devices/                       # ESP32 management
│   └── profile/                       # Profile + preferences
│
├── services/
│   ├── websocket_service.dart         # Socket.IO client
│   └── fcm_service.dart               # Firebase messaging
│
└── shared/
    └── widgets/shared_widgets.dart    # Buttons, fields, chips
```

Each feature follows **Clean Architecture**:
```
feature/
  ├── data/          # API calls, repository implementations
  ├── domain/        # Models, abstract repository interfaces
  └── presentation/
      ├── bloc/      # BLoC events, states, logic
      ├── screens/   # UI screens
      └── widgets/   # Feature-specific widgets
```

---

## 🗄️ Database Design

### Core Tables

```sql
-- Users (all roles)
CREATE TABLE users (
  id            INT PRIMARY KEY AUTO_INCREMENT,
  name          VARCHAR(100) NOT NULL,
  email         VARCHAR(100) UNIQUE NOT NULL,
  password_hash VARCHAR(255) NOT NULL,
  role          ENUM('admin','teacher','parent','student'),
  phone         VARCHAR(20),
  school_id     INT,
  is_active     BOOLEAN DEFAULT TRUE,
  created_at    TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Students
CREATE TABLE students (
  id              INT PRIMARY KEY AUTO_INCREMENT,
  user_id         INT,                        -- links to parent
  name            VARCHAR(100) NOT NULL,
  roll_number     VARCHAR(20) UNIQUE NOT NULL,
  class_name      VARCHAR(10) NOT NULL,
  grade           INT NOT NULL,
  section         CHAR(1) NOT NULL,
  gender          ENUM('male','female','other'),
  date_of_birth   DATE,
  address         TEXT,
  status          ENUM('active','inactive','graduated','transferred'),
  enrolled_at     DATE,
  FOREIGN KEY (user_id) REFERENCES users(id)
);

-- RFID Cards
CREATE TABLE rfid_cards (
  id           INT PRIMARY KEY AUTO_INCREMENT,
  student_id   INT UNIQUE,
  uid          VARCHAR(20) UNIQUE NOT NULL,
  is_active    BOOLEAN DEFAULT TRUE,
  assigned_at  TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  expires_at   DATE,
  FOREIGN KEY (student_id) REFERENCES students(id)
);

-- Attendance Logs
CREATE TABLE attendance_logs (
  id           INT PRIMARY KEY AUTO_INCREMENT,
  student_id   INT NOT NULL,
  rfid_card_id INT,
  device_id    INT,
  scan_type    ENUM('entry','exit','unknown'),
  scanned_at   TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  gate_name    VARCHAR(50),
  is_manual    BOOLEAN DEFAULT FALSE,
  note         TEXT,
  FOREIGN KEY (student_id) REFERENCES students(id)
);

-- ESP32 Devices
CREATE TABLE devices (
  id           INT PRIMARY KEY AUTO_INCREMENT,
  name         VARCHAR(100) NOT NULL,
  gate_name    VARCHAR(50),
  ip_address   VARCHAR(20),
  firmware     VARCHAR(20),
  is_online    BOOLEAN DEFAULT FALSE,
  last_ping    TIMESTAMP
);
```

---

## 🔌 API Overview

### Authentication
| Method | Endpoint | Description |
|--------|----------|-------------|
| POST | `/api/auth/login` | Login with email + password + role |
| POST | `/api/auth/refresh` | Refresh access token |
| POST | `/api/auth/logout` | Invalidate refresh token |
| POST | `/api/auth/send-otp` | Send password reset OTP |
| POST | `/api/auth/verify-otp` | Verify OTP code |
| POST | `/api/auth/reset-password` | Set new password |

### Students
| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/api/students` | List all students (with filters) |
| POST | `/api/students` | Add new student |
| GET | `/api/students/:id` | Get student profile |
| PUT | `/api/students/:id` | Update student |
| DELETE | `/api/students/:id` | Delete student |
| POST | `/api/students/:id/rfid` | Assign RFID card |
| DELETE | `/api/students/:id/rfid` | Unassign RFID card |

### Attendance
| Method | Endpoint | Description |
|--------|----------|-------------|
| POST | `/api/attendance/scan` | ESP32 posts scan event |
| GET | `/api/attendance/today` | Today's attendance log |
| GET | `/api/attendance/student/:id` | Student history |
| POST | `/api/attendance/manual` | Manual mark |
| GET | `/api/attendance/export` | Export CSV/PDF |

### WebSocket Events
| Event | Direction | Payload |
|-------|-----------|---------|
| `rfid_scan` | Server → Client | `{ studentName, cardUid, scanType, time, gate }` |
| `unknown_scan` | Server → Client | `{ cardUid, gate, time }` |
| `device_status` | Server → Client | `{ deviceId, isOnline }` |
| `lockdown` | Client → Server | `{ active: true/false }` |

---

## 🔧 Hardware Setup

### Components Required
| Component | Quantity | Purpose |
|-----------|----------|---------|
| ESP32 Dev Board | 1 per gate | WiFi + logic controller |
| RC522 RFID Reader | 1 per gate | Reads MIFARE 13.56MHz cards |
| RFID Cards/Fobs | Per student | Student identity token |
| 5V Power Supply | 1 per gate | Power the ESP32 |
| Jumper Wires | As needed | Connections |

### ESP32 → RC522 Wiring
```
RC522 Pin  →  ESP32 Pin
SDA        →  GPIO 5  (SS)
SCK        →  GPIO 18 (SCLK)
MOSI       →  GPIO 23
MISO       →  GPIO 19
RST        →  GPIO 4
GND        →  GND
3.3V       →  3.3V
```

### ESP32 Arduino Code Flow
```cpp
void loop() {
  if (rfid.PICC_IsNewCardPresent() && rfid.PICC_ReadCardSerial()) {
    String uid = getUID();
    postToServer(uid, GATE_NAME);   // HTTP POST to Node.js
    rfid.PICC_HaltA();
  }
}

void postToServer(String uid, String gate) {
  HTTPClient http;
  http.begin("http://SERVER_IP:3000/api/attendance/scan");
  http.addHeader("Content-Type", "application/json");
  http.addHeader("X-Device-Key", DEVICE_SECRET);
  String body = "{\"uid\":\"" + uid + "\",\"gate\":\"" + gate + "\"}";
  http.POST(body);
  http.end();
}
```

---

## 🚀 Installation

### Prerequisites
- Flutter 3.16+ installed
- Android Studio / VS Code
- Node.js 18+
- MySQL 8.0
- Firebase project (for FCM)

### 1. Clone the repository
```bash
git clone https://github.com/yourusername/eduguard-rfid.git
cd eduguard-rfid
```

### 2. Flutter App Setup
```bash
cd flutter_app
flutter pub get
```

Create `.env` in project root:
```env
BASE_URL=http://192.168.1.100:3000/api
WS_URL=ws://192.168.1.100:3000
```

Add `google-services.json` (Android) to `android/app/`
Add `GoogleService-Info.plist` (iOS) to `ios/Runner/`

```bash
flutter run
```

### 3. Backend Setup
```bash
cd backend
npm install
cp .env.example .env
# Fill in your MySQL credentials and JWT secret
npm run dev
```

### 4. Database Setup
```bash
mysql -u root -p < database/schema.sql
mysql -u root -p < database/seed.sql   # optional demo data
```

### 5. Firebase Setup
1. Create project at [console.firebase.google.com](https://console.firebase.google.com)
2. Enable Cloud Messaging
3. Download config files and add to respective platform folders
4. Add your FCM Server Key to backend `.env`

---

## 🔑 Environment Variables

### Flutter (.env)
```env
BASE_URL=http://YOUR_SERVER_IP:3000/api
WS_URL=ws://YOUR_SERVER_IP:3000
```

### Backend (.env)
```env
PORT=3000
DB_HOST=localhost
DB_PORT=3306
DB_NAME=eduguard_db
DB_USER=root
DB_PASS=yourpassword

JWT_SECRET=your_super_secret_jwt_key
JWT_EXPIRES_IN=15m
JWT_REFRESH_SECRET=your_refresh_secret
JWT_REFRESH_EXPIRES_IN=7d

FCM_SERVER_KEY=your_firebase_server_key
DEVICE_SECRET=esp32_shared_secret
```

---

## 👥 User Roles

### 🔴 Admin
- Full system access
- Manage students, teachers, parents
- Assign / revoke RFID cards
- View live scan feed
- Generate and export reports
- Manage ESP32 devices
- Activate emergency lockdown
- View security audit logs

### 🟢 Teacher
- View class roster
- Mark manual attendance
- View student profiles in their classes
- See attendance history

### 🟡 Parent
- View child's live status (In School / Left / Absent)
- Entry/exit history with times
- Attendance percentage for the month
- Configure push notification preferences

### 🔵 Student
- View own attendance history
- Check RFID card status (Active / Inactive)
- See entry/exit times

---

## 📱 Screens & Modules

| Module | Screens | Description |
|--------|---------|-------------|
| **Auth** | Splash, Onboarding (3), Login, Forgot Password, OTP, Reset Password | Full auth flow with biometric |
| **Dashboard** | Admin, Teacher, Parent, Student | Role-aware dashboards |
| **Students** | List, Profile (3 tabs), Add/Edit, Assign RFID | Full student CRUD |
| **Attendance** | Live Feed, Daily Log, Manual Mark | Real-time + historical |
| **Reports** | Overview, By Class | Charts + CSV/PDF export |
| **Notifications** | List, Settings | FCM + per-type toggles |
| **Security** | Alerts, Audit Log, Lockdown | Campus security |
| **Devices** | Device List, Add Device | ESP32 management |
| **Profile** | View, Edit, Change Password | User settings |

---

## 🔒 Security Features

- **JWT tokens** — short-lived access (15min) + long-lived refresh (7d)
- **Role-based access control** — GoRouter guards + API middleware
- **Biometric authentication** — local_auth (fingerprint/face)
- **Unknown card detection** — instant alert + admin notification
- **Emergency lockdown** — software-controlled gate disable
- **Audit logging** — every admin action is timestamped and stored
- **RFID card deactivation** — instant remote card block
- **Device authentication** — shared secret between ESP32 and server

---

## 🔔 Push Notifications

Notification types and default states:

| Notification | Default | Audience |
|-------------|---------|----------|
| Child Entry Alert | ✅ ON | Parent |
| Child Exit Alert | ✅ ON | Parent |
| Unknown Card Scan | ✅ ON | Admin |
| Absent Alert | ✅ ON | Parent + Admin |
| Late Arrival | ✅ ON | Parent |
| Device Offline | ✅ ON | Admin |
| Daily Summary | ✅ ON | Admin + Teacher |

---

## 📡 Real-Time Flow

```
1. Student taps RFID card at gate
         ↓
2. ESP32 RC522 reads card UID
         ↓
3. ESP32 HTTP POST → /api/attendance/scan
         ↓
4. Node.js validates UID against rfid_cards table
         ↓
5. Writes entry to attendance_logs (MySQL)
         ↓
6. Socket.IO emits 'rfid_scan' event to all clients
         ↓
7. Flutter WebSocketService receives event
         ↓
8. AttendanceBloc adds LiveScanReceived
         ↓
9. Live feed screen updates (slide-in animation)
         ↓
10. FCM notification → Parent phone
    "Aisha Khan entered school at 07:52 AM"
```

---

## 🗺️ Roadmap

### Version 1.0 (Current)
- [x] Flutter app (Android)
- [x] 4-role authentication with JWT
- [x] Real-time RFID attendance (WebSocket)
- [x] Student management (CRUD + RFID assign)
- [x] Live scan feed with animation
- [x] Daily attendance log + manual override
- [x] Push notifications (FCM)
- [x] Reports with charts + export
- [x] Security module (lockdown + alerts)
- [x] ESP32 device management
- [x] Role-based navigation (GoRouter)

### Version 1.1
- [ ] iOS support
- [ ] Offline mode with sync queue
- [ ] Face recognition at gates
- [ ] Parent-teacher messaging
- [ ] Fee management integration

### Version 2.0
- [ ] Web admin dashboard (React)
- [ ] Multi-school support
- [ ] AI-based attendance prediction
- [ ] Bus tracking integration
- [ ] Visitor management system

---

## 🤝 Contributing

Contributions are welcome!

1. Fork the repository
2. Create your feature branch: `git checkout -b feature/amazing-feature`
3. Commit your changes: `git commit -m 'Add amazing feature'`
4. Push to the branch: `git push origin feature/amazing-feature`
5. Open a Pull Request

---

## 👨‍💻 Author

**Somprakash Arun**
- 📧 Email: somprakasharun@gmail.com
- 🎓 B.Tech Computer Science Engineering (2027)
- 💼 Flutter Developer | IoT Enthusiast

---

## 📄 License

This project is licensed under the MIT License — see the [LICENSE](LICENSE) file for details.

---

<div align="center">

**Built with ❤️ using Flutter, Node.js, MySQL, and ESP32**

⭐ Star this repo if you found it helpful!

</div>
