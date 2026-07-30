# SAJDAH

<p align="center">
  <img src="assets/images/app_icon.png" width="140" alt="Sajdah Logo" />
</p>

<p align="center">
  <strong>Every Moment Towards Allah • Namaz Timetable & Islamic Companion</strong>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Flutter-3.29.0-02569B?logo=flutter" alt="Flutter">
  <img src="https://img.shields.io/badge/Dart-3.11.5-0175C2?logo=dart" alt="Dart">
  <img src="https://img.shields.io/badge/Architecture-GetX-8E44AD" alt="GetX">
  <img src="https://img.shields.io/badge/License-MIT-green.svg" alt="License">
</p>

---

## 🌟 Overview

**SAJDAH** is a modern, offline-first Islamic Prayer Companion application built with Flutter & GetX. Designed with a luxury glassmorphism UI system, it provides high-precision prayer timetables, real-time countdowns, an interactive Qibla compass, comprehensive daily supplications (Duas), and local prayer notification alarms tailored for Manipur and locations worldwide.

---

## ✨ Features

- 📅 **Offline Prayer Timetable**: High-accuracy daily and monthly prayer schedules (Sahri, Fajr, Sunrise, Ishraq, Numit Yungba, Zuhr, Asr, Makruh, Maghrib, Isha).
- ⏱️ **Live Countdown & Active Status**: 60FPS tick engine displaying active prayer remaining time and smooth progress bar for the upcoming prayer.
- 🧭 **Interactive Qibla Compass**: Live hardware compass needle targeting Kaaba direction (~277.5° WNW) with GPS location fallback.
- 🤲 **Comprehensive Dua Collection**: 100+ daily supplications categorized by activity with bold titles, references, and instant search.
- 🕌 **Nearby Mosque Finder**: Integrated Google Maps API lookup with curated offline fallback for mosques in Manipur (Imphal region).
- ⚡ **Instant Native Splash Screen**: Zero-delay Android OS launch screen featuring custom Sajdah emblem.
- 🎨 **Material 3 & Glassmorphic UI**: Vibrant glassmorphic card design with dark & light theme modes and English/Manipuri localization.
- 🔔 **Local Notifications**: Configurable prayer reminders and Athan notification alarms.

---

## 📱 Screenshots

| Home & Countdown | Timetable View | Qibla Compass | Dua Collection |
| :---: | :---: | :---: | :---: |
| ![Home](assets/screenshots/home.png) | ![Timetable](assets/screenshots/timetable.png) | ![Qibla](assets/screenshots/qibla.png) | ![Dua](assets/screenshots/dua.png) |

---

## 🛠️ Tech Stack

- **Framework**: Flutter (v3.29+)
- **Language**: Dart (v3.11+)
- **State Management**: GetX
- **Design**: Material 3 & Glassmorphism
- **Storage**: GetStorage
- **Typography**: Google Fonts (Outfit & Islamic Arabic fonts)
- **Notifications**: Flutter Local Notifications & Timezone
- **Calculations**: Adhan & Intl

---

## 📂 Folder Structure

```
lib/
├── core/
│   ├── localization/      # App translations (English & Manipuri)
│   ├── services/          # Storage, Clock & Notification services
│   ├── theme/             # Modern AppTheme & Glassmorphic color palette
│   └── utils/             # Prayer calculation engine
├── data/
│   ├── models/            # Prayer, Dua, Mosque & Event data models
│   └── repository/        # Local data repositories
├── modules/
│   ├── dua/               # Supplications list & search
│   ├── home/              # Hero card, prayer strip & mosque finder
│   ├── main/              # Bottom navigation root
│   ├── qibla/             # Live Qibla compass view
│   ├── settings/          # Language, theme & alarm preferences
│   ├── splash/            # Native & animated splash views
│   └── timetable/         # Monthly interactive prayer timetable
├── routes/                # GetX named routes
└── widgets/               # Reusable GlassCard & Hero components
```

---

## 🚀 Installation & Setup

```bash
# Clone the repository
git clone https://github.com/Kanglei-Inovations/sajdah.git

# Navigate to project directory
cd sajdah

# Install dependencies
flutter pub get

# Run the app
flutter run
```

---

## 📦 Build Release APK

```bash
# Build split signed Release APKs (~35 MB per device architecture)
flutter build apk --split-per-abi --release
```

---

## 📥 Download Latest APK

[Download Latest Release APK](https://github.com/Kanglei-Inovations/sajdah/releases/latest/download/app-release.apk)


---

## 🗺️ Roadmap

- [ ] Prayer Tracker & Habit Logger
- [ ] Complete Quran Reader with Audio Recitations
- [ ] Digital Tasbeeh Counter
- [ ] Zakat Calculator
- [ ] Ramadan Special Schedule
- [ ] Islamic AI Assistant

---

## 📄 License

Distributed under the MIT License. See `LICENSE` for details.

---

## 👥 Author

Created with ❤️ for the Muslim Ummah by **Kanglei Innovations**.
