<div align="center">

# 🧱 Soft Clay Brick Breaker
### A premium, fully offline brick breaker game built with Flutter.

[![Flutter](https://img.shields.io/badge/Flutter-%2302569B.svg?style=for-the-badge&logo=Flutter&logoColor=white)](https://flutter.dev)
[![Android](https://img.shields.io/badge/Android-3DDC84?style=for-the-badge&logo=android&logoColor=white)](https://android.com)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg?style=for-the-badge)](https://opensource.org/licenses/MIT)

<br/>

**Experience an obsessive focus on soft, tactile, clay-like UI aesthetics.**

<br/>

![Clay Breaker Gameplay](assets/clay_breaker.png)

<br/>

[<kbd> <br> ⬇️ Download Latest APK <br> </kbd>](https://github.com/EveningLantern/minimal_games/releases/download/v1.0.0/clay_breaker.apk)
*(Note: Be sure to update this link with your actual GitHub Release URL once you publish)*

<br/>
<br/>

</div>

## ✨ Features

- **🎨 "Soft Clay" Aesthetic:** Every element uses soft drop shadows with no hard edges, creating a warm, neumorphic feel.
- **⚡ 60 FPS Custom Game Engine:** Rendering loop powered entirely by Flutter's `CustomPainter` and `Canvas` API. Zero external game engines.
- **📴 100% Offline:** No internet permissions required. Fully playable anytime, anywhere.
- **🎯 Classic Physics:** Accurate ball reflection off the paddle and walls, with paddle-controlled angle manipulation.
- **🏆 High Scores:** Persistent local storage of your top 10 scores.
- **✨ Micro-interactions:** Haptic feedback on brick hits, particle bursts, and satisfying animations.

## 🎨 Visual Identity

The game adheres to a strict "Soft Clay" design language:
- **Background:** Warm parchment (`#EDE8E3`)
- **Surface:** Off-white clay (`#F5F0EC`)
- **Accents:** Dusty rose (`#E8A598`), Mist blue (`#A8C4D4`), Warm sand (`#D4B896`)
- **Typography:** Soft rounded fonts (Nunito/Comfortaa)

## 🚀 How to Run Locally

1. **Clone the repository:**
   ```bash
   git clone https://github.com/YOUR_USERNAME/minimal_games.git
   cd minimal_games
   ```

2. **Get dependencies:**
   ```bash
   flutter pub get
   ```

3. **Run the app:**
   ```bash
   flutter run
   ```

## 📦 Building the APK

To generate a release APK for Android and update your download link, run:

```bash
flutter build apk --release
```
The APK will be generated at `build/app/outputs/flutter-apk/app-release.apk`. 
Upload this file to a new GitHub Release to make the "Download" button at the top of this page functional!
