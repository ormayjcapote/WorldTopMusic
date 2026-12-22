<p align="center">
  <img src="Assets/AppIcon.png" width="128" height="128" alt="WorldTopMusic App Icon" />
</p>

<h1 align="center">WorldTopMusic for macOS</h1>

<p align="center">
  <strong>Explore real-time global music charts across 29+ countries and play songs instantly on your favorite free or paid streaming service.</strong><br/>
  <em>Explora los rankings oficiales de música de casi 30 países en tiempo real y reproduce canciones al instante en tu servicio de streaming favorito (gratis o de pago).</em>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/macOS-13.0%2B-000000?style=flat-square&logo=apple&logoColor=white" alt="macOS 13.0+" />
  <img src="https://img.shields.io/badge/Arch-Universal%20(Intel%20%2B%20Apple%20Silicon)-1479f2?style=flat-square&logo=apple&logoColor=white" alt="Universal Intel + Apple Silicon" />
  <img src="https://img.shields.io/badge/Swift-5.8%2B-F05138?style=flat-square&logo=swift&logoColor=white" alt="Swift 5.8+" />
  <img src="https://img.shields.io/badge/SwiftUI-Native-007AFF?style=flat-square&logo=swift&logoColor=white" alt="SwiftUI Native" />
  <img src="https://img.shields.io/badge/License-MIT-green?style=flat-square" alt="MIT License" />
  <a href="https://ormayjcapote.github.io/#app-worldtopmusic">
    <img src="https://img.shields.io/badge/All%20Apps-Portal-00c4d6?style=flat-square" alt="All Apps Portal" />
  </a>
  <a href="https://www.paypal.com/donate/?business=ormayjcapote%40gmail.com&no_recurring=0&item_name=Support+WorldTopMusic+for+macOS&currency_code=USD">
    <img src="https://img.shields.io/badge/Donate-PayPal-00457C?style=flat-square&logo=paypal&logoColor=white" alt="Donate via PayPal" />
  </a>
</p>

---

<p align="center">
  <img src="Assets/screenshot.jpg" width="860" alt="WorldTopMusic macOS Screenshot" />
</p>

## ✨ Features / Características

- 🌍 **Global Real-Time Charts / Rankings Mundiales en Tiempo Real**: Browse official charts from 29+ countries across the Americas, Europe, Asia, Oceania, and Africa — with instant country search and continent filtering.
- 📊 **10 Music Charts / 10 Listas de Top Music**:
  - Top 10, Top 25 & Top 50 Songs
  - Top 10 Albums & Top 10 Music Videos
  - Top 10 by Genre: Pop, Latin, Hip-Hop / Rap, Rock & Electronic
- 🎧 **17 Free & Paid Streaming Services / 17 Plataformas Gratis y de Pago**:
  - **Free / Gratis**: Built-in 30s audio preview (`AVPlayer`), YouTube, YouTube Music, SoundCloud, Audiomack, Bandcamp, Mixcloud & Shazam.
  - **Paid / Pago**: Spotify, Apple Music, Amazon Music, TIDAL, Deezer, Qobuz (Hi-Res), Pandora, Napster, Anghami & JioSaavn.
- 🔗 **Native App Sync / Sincronización con tu App Favorita**: Automatically detects installed macOS desktop apps (**Spotify, Apple Music, TIDAL, Deezer**) to open songs via native deep links, plus built-in **Play/Pause, Next & Previous** remote controls for Spotify and Apple Music.
- 🌗 **Light, Dark & System Themes / Tema Claro, Oscuro y Sistema**: Switch appearance anytime from the toolbar.
- 🗣️ **Bilingual UI (EN / ES)**: Instant live switching between English and Spanish without restarting.
- ⚡ **100% Native & Universal (Intel + Apple Silicon)**: Built purely with SwiftUI, AppKit, and AVFoundation as a Universal Binary (`x86_64` + `arm64`) — no Electron, no API keys required.

---

## 📦 Installation / Instalación

### Option 1: Download the Universal `.dmg` Installer (Recommended — Intel + Apple Silicon)
1. Go to the [**Releases**](../../releases/latest) page and download `WorldTopMusic-1.0.dmg` (Universal Binary: Intel `x86_64` + Apple Silicon `arm64`).
2. Open the `.dmg` file and drag **WorldTopMusic.app** into your **Applications** folder.
3. Launch **WorldTopMusic** from Spotlight or Applications.

> **Note on macOS Gatekeeper**: Since this is an open-source unsigned build, the first time you open it you may need to right-click `WorldTopMusic.app` → **Open** → **Open**.

### Option 2: Build from Source / Compilar desde el código fuente
Requires macOS 13.0+ and Xcode Command Line Tools (no full Xcode required):

```bash
git clone https://github.com/ormayjcapote/WorldTopMusic.git
cd WorldTopMusic
./build.sh
open build/WorldTopMusic.app
```

To generate the `.dmg` installer locally:
```bash
./create_dmg.sh
```

---

## 💖 Support the Developer / Apoya al Desarrollador

If you enjoy **WorldTopMusic**, consider supporting its development with a voluntary donation via PayPal:

- **PayPal**: `ormayjcapote@gmail.com`
- [**Donate via PayPal**](https://www.paypal.com/donate/?business=ormayjcapote%40gmail.com&no_recurring=0&item_name=Support+WorldTopMusic+for+macOS&currency_code=USD)

---

## 📄 License / Licencia

This project is licensed under the **MIT License** — see the [LICENSE](LICENSE) file for details.

---

🌐 **More Free Open-Source macOS Apps / Más apps gratuitas:** [ormayjcapote.github.io](https://ormayjcapote.github.io/)
