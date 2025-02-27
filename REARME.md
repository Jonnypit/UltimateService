
# UltimateService

UltimateService is a modern iOS application built with **SwiftUI**, **MVVM**, and **SwiftData**.
It helps users schedule, track, and manage service jobs such as lawn mowing, pool cleaning, and paint repair.

---

## 🚀 Features
- Create and edit service jobs with customer details, contact info, service type, scheduling, and notes.
- Track job history with filtering by:
  - Completion status
  - Date range (last 7, last 30, this year, all)
  - Free-text search
- Group jobs by month for easy review.
- Local notifications for upcoming jobs.
- Haptic feedback integration for polished UX.
- SwiftData persistence with customizable service type categories.

---

## 🛠️ Tech Stack
- **SwiftUI** + **MVVM Architecture**
- **SwiftData** for persistence
- **XCTest** for unit testing
- **Xcode 15** / **iOS 18**

---

## 📂 Project Structure
```
UltimateService/
 ├─ App/                 # Entry point and root tabs
 ├─ Helpers/             # Utilities (Color+Hex, Date formatting, Haptics)
 ├─ Models/              # SwiftData entities (ServiceJob, ServiceTypeItem, etc.)
 ├─ Services/            # Local notification service and more
 ├─ ViewModels/          # ObservableObject view models for screens
 ├─ Views/               # SwiftUI screens (Jobs, History, Settings)
 └─ UltimateServiceApp.swift
UltimateServiceTests/     # Unit tests
```

---

## ✅ Testing
Run all tests with:
```
⌘U (in Xcode)
```

Current suite includes:
- **HapticsTests**
- **HistoryViewModelTests**
- **JobListViewModelTests**
- **JobFormViewModelTests**

---

## 📸 Screenshots
_Add screenshots of the app UI here once available._

---

## 📄 License
This project is released under the MIT License.
You are free to use, modify, and distribute this software.
