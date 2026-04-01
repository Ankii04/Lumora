# Lumora 🌟

**Lumora** is a high-performance, collaborative real-time relationship platform designed for individuals or small groups to connect, share moods, and collaborate on ideas. Built with a focus on **Enterprise-Grade reliability** and **Premium UX**, Lumora demonstrates advanced mobile engineering patterns.

---

## 🚀 Key Features

### 📡 Real-Time Collaboration
*   **Reactive Messaging:** Instant chat powered by Supabase Real-time Streams and PostgreSQL.
*   **Mood Synchronization:** Share how you're feeling in real-time with your connection, featuring automated phase updates.
*   **Interactive Sticky Notes:** Create, color-code, and share notes with private or shared visibility levels.

### 🛡️ Enterprise-Grade Engineering
*   **Production Monitoring:** Integrated **Firebase Crashlytics** for real-time error tracking and health monitoring.
*   **User Analytics:** Instrumented with **Firebase Analytics** to understand user behavior and engagement patterns.
*   **Offline-First Resilience:** Implemented a robust local caching layer using `SharedPreferences` to ensure data availability during network transitions.

### 📍 Intelligent Sensing
*   **Location Check-ins:** Integrated `geolocator` for proximity-based check-ins, allowing users to see where moods were shared (Enterprise sensor integration).
*   **Smart Notifications:** Sophisticated notification system via **Firebase Cloud Messaging (FCM)** for real-time alerts.

### 🎨 Premium UI/UX
*   **Micro-Animations:** Fluid interactions powered by **Lottie** and `flutter_animate`.
*   **Custom Design System:** A sleek, dark-themed interface utilizing custom gradients, Google Fonts (Pacifico/Poppins), and glassmorphism elements.
*   **Rich Text Editor:** Integrated `flutter_quill` for advanced note-taking and content creation.

---

## 🛠️ Tech Stack

-   **Frontend:** [Flutter](https://flutter.dev/) / [Dart](https://dart.dev/)
-   **Backend:** [Supabase](https://supabase.com/) (Auth, Database, Storage, Real-time)
-   **Cloud Infrastructure:** [Firebase](https://firebase.google.com/) (FCM, Crashlytics, Analytics)
-   **Architecture:** Feature-driven clean architecture with service-based dependency management.
-   **State Management:** Reactive Streams and Stateful UI components.
-   **Local Storage:** Path Provider & SharedPreferences (Caching).

---

## 📥 Getting Started

### Prerequisites
-   Flutter SDK (>= 3.4.0)
-   A Supabase Project
-   A Firebase Project

### Installation
1.  **Clone the repository:**
    ```bash
    git clone https://github.com/Ankii04/Lumora.git
    ```
2.  **Install dependencies:**
    ```bash
    flutter pub get
    ```
3.  **Configure Environment:**
    -   Update `lib/config/supabase_config.dart` with your Supabase URL and Anon Key.
    -   Add your `google-services.json` (Android) and `GoogleService-Info.plist` (iOS) to the respective directories.
4.  **Run the app:**
    ```bash
    flutter run
    ```

---

## 📜 License
Distribute under the MIT License.

---

*“Engineered for connection, optimized for performance.”*
