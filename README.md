# Alarttrade Mobile App (4H MA Scanner Dashboard)

## Overview
Welcome to the front-end mobile application repository for **Alarttrade**. This repository contains the Flutter codebase for a polished, professional-grade cryptocurrency monitoring dashboard. 

**⚙️ Backend Application Repository:** You can view the backend scanning engine and API that powers this mobile application here: [Alarttrade Backend](https://github.com/Abrahamndem/tradealertbackend.git)

## Main Purpose
The main purpose of the Alarttrade mobile application is to serve as a user interface for a **4H MA Scanner & Smart Watchlist**. It allows users to continuously monitor a manually created watchlist of coins using a predefined 4-hour trading strategy. 

**Important Note:** The application is **NOT** a trading bot. It does not execute trades, provide financial advice, or automatically buy or sell cryptocurrencies. Its sole responsibility is to allow users to manage their watchlists, receive immediate notifications when specific technical conditions are met (Red-to-Green GCDW and Bearish Parabolic SAR dot overlap with the Ichimoku Cloud on the 4H timeframe), and provide a clear, intuitive display of market-quality analysis data for decision support.

## Key Features
* **Manual Watchlists & Search:** Users can search (debounced, real-time via Binance catalog API) and manually curate their watchlists.
* **Real-time Notifications:** Listen for push notifications and alarms immediately after the backend confirms a trading setup.
* **Professional Trading Dashboard UI:** A high-fidelity, Binance/Bybit-inspired dark-mode user interface with component-driven design (signal rows, criteria steppers, etc.).
* **Quality Analysis Metrics:** View deep market quality analysis (such as liquidity, volume, market cap, and whale accumulation) completely independent of the core signal generation.
* **Cross-Platform:** Built with Flutter, allowing for seamless deployment on both iOS and Android platforms.

## Getting Started (Local Development)
1. **Clone the repository:**
   ```bash
   git clone https://github.com/Abrahamndem/alartmoblie.git
   cd alartmoblie
   ```
2. **Install dependencies:**
   ```bash
   flutter pub get
   ```
3. **Run the App:**
   ```bash
   flutter run
   ```
   *Make sure you have an emulator running or a physical device connected.*

## Technical Stack
* **Framework:** Flutter (Dart)
* **State Management:** Riverpod / Provider
* **Networking:** HTTP (interacting with the FastAPI backend)
* **Local Storage:** Secure storage for authentication tokens and user settings

## Design Principles
* **Visual Excellence:** Ensuring visual parity with professional trading platforms (dark/light themes, smooth transitions).
* **Clear Data Separation:** The UI cleanly separates active trading signals from quality metrics, ensuring users understand that the signal criteria are fully rule-based and independent of the quality score.
