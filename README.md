# 📈 FinTrade

<div align="center">
  <p><strong>A production-ready, highly-performant mock stock trading application built in Flutter.</strong></p>
  <p>Engineered following strict clean architecture principles, state immutability, and designed to effortlessly handle high-frequency realtime market updates.</p>
</div>

---

## ✨ Features

- **🔴 Live Market Feed**: A singleton simulated market feed generating sub-second price ticks for 10 top stocks.
- **📋 Multiple Watchlists**: Create, rename, delete, and fully customize your watchlists.
- **✋ Drag-and-Drop Reordering**: Intuitively rearrange stocks in your watchlist with native feel.
- **⚡ Fast Execution (Mock)**: Place Buy & Sell orders instantly with live margin calculation.
- **💼 Live Portfolio & P&L**: Track your active holdings and watch your profit/loss update in absolute real-time without scrolling lag.
- **💾 Persistent Storage**: All watchlists, order history, wallet balance, and holdings are saved locally across restarts using Hive.

---

## 🏗️ Architecture & Engineering Principles

### 1. Feature-First Directory Structure
The codebase follows a modular **feature-first** architecture. This keeps related blocs, models, and UI components closely grouped for maximum scalability and maintainability.

```text
lib/
├── core/
│   ├── di/                 # Dependency Injection (get_it)
│   ├── routing/            # Navigation (go_router)
│   ├── theme/              # Material 3 Themes
│   └── widgets/            # Global shared widgets
├── features/
│   ├── holdings/           # Portfolio & Holdings logic
│   ├── market/             # Root market feed & ticks
│   ├── orders/             # Order ticket execution
│   ├── wallet/             # Margin & Balance
│   └── watchlist/          # Multiple Watchlist management
└── main.dart               # App Entrypoint
```

### 2. State Management (`flutter_bloc`)
- **Single Source of Truth**: A singleton `MarketFeedService` acts as the root realtime feed. The `MarketBloc` listens to this stream and propagates updates via state emissions.
- **Targeted Rebuilds (`BlocSelector`)**: To handle high-frequency ticking, standard `BlocBuilder` across entire lists is strictly avoided. Instead, individual components (like `StockRow` and `HoldingRow`) use `BlocSelector` bound strictly to a specific stock symbol. When a stock ticks, *only* the text rendering that exact price rebuilds, ensuring steady 60fps rendering.

### 3. Absolute Precision
Floating-point drift is a critical issue in financial software. 
- **Internal Calculations**: All internal logic uses the `decimal` package, parsing Strings directly from the feed.
- **Storage**: The wallet balance is stored as an integer representing the lowest currency denomination (Paise / Cents). e.g., `₹100.50` is stored as `10050`.

### 4. Persistence (`Hive`)
- Fast, synchronous NoSQL database (`hive`) powers the storage.
- Storage logic is strictly confined to `Repository` classes (`WatchlistRepository`, `WalletRepository`, `PortfolioRepository`). Blocs depend entirely on repositories, allowing easy swapping of Hive for a REST/WebSocket API backend in the future.

---

## 🛠️ Technology Stack

- **Framework:** Flutter (Stable)
- **Language:** Dart 3+
- **State Management:** `flutter_bloc`, `equatable`
- **Navigation:** `go_router` (including `ShellRoute` for Bottom Navigation)
- **Dependency Injection:** `get_it`
- **Persistence:** `hive`, `hive_flutter`
- **Precision Math:** `decimal`
- **UI/UX:** Material 3, clean aesthetic heavily inspired by professional trading apps like Zerodha Kite.

---

## 🎥 Walkthrough Video
A short walkthrough video demonstrating each feature end-to-end is included as part of the submission (e.g. Loom or attached MP4). See `walkthrough.mp4` or the provided link.

---

## 🚀 Getting Started

### Prerequisites
- Flutter SDK (Stable)
- Dart 3+

### Setup Instructions

1. **Clone the repository**
   ```bash
   git clone https://github.com/dhruv/fintrade.git
   cd fintrade
   ```

2. **Fetch dependencies**
   ```bash
   flutter pub get
   ```

3. **Generate Hive Adapters** 
   *(Already checked in, but required if you modify models in the future)*
   ```bash
   flutter pub run build_runner build --delete-conflicting-outputs
   ```

4. **Run the application**
   ```bash
   flutter run
   ```

---

## 📸 Design Philosophy
The UI follows a dense, clean, and professional aesthetic. Extraneous animations are avoided in favor of subtle color flashes (Green/Red) indicating price ticks, maximizing information density for active traders.

<div align="center">
  <i>Built with ❤️ using Flutter.</i>
</div>
