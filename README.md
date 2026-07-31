# 021 Trading App Flutter Assignment

A fully functional, responsive Flutter trading application built for the 021 Trading App Assignment.

## Features

This app provides a seamless and modern trading experience with the following features:

- **Watchlist**: Create and manage multiple watchlists. Add stocks from a pre-defined universe (RELIANCE, TCS, INFY, HDFCBANK, ICICIBANK, etc.) and view live price updates.
- **Market Data**: A mock market-data feed simulating real-time price updates. Supports multiple tick rates (Standard: 500ms, Fast: 100ms, Stress Test: 20ms) configurable directly from the Market screen. 
- **Order Management**: Execute Buy and Sell orders using a responsive bottom sheet. Orders are processed with a mock wallet and saved to your history.
- **Order History**: View all past orders, complete with sorting options (by Time, Symbol, and Value).
- **Portfolio & Holdings**: View your currently held stocks. Displays live P&L (Profit & Loss) metrics that recalculate on every market tick without jank. 
- **Global Ticker**: A live, scrolling market ticker on the app's header across all tabs.
- **Swipe-to-Navigate**: Fluid gesture-based navigation using `PageView` between main app sections.

## Tech Stack & Architecture

- **Framework**: Flutter (stable channel)
- **State Management**: `flutter_bloc`
- **Local Storage**: `hive` and `hive_flutter` for persisting watchlists, orders, and wallet balance.
- **Dependency Injection**: `get_it`
- **Routing**: `go_router`
- **Currency Handling**: Custom `CurrencyFormatter` relying on `intl` to handle precise INR formatting.
- **Mock Feed**: A `dart:async` Stream based mock data layer ensuring deterministic but randomly fluctuating price changes.

## Performance Focus

- Extensive use of `BlocSelector` ensures that UI components (like individual holding rows or watchlist items) only rebuild when their specific stock ticks. 
- Avoidance of parent-level rebuilds on market ticks.
- Graceful handling of edge cases (e.g., zero state views, sufficient margin validation).

## Getting Started

The app is built to run immediately without any backend or external setup. 

```bash
# Get dependencies
flutter pub get

# Generate Hive adapters (if making changes to models)
flutter pub run build_runner build --delete-conflicting-outputs

# Run the app
flutter run
```

## Architecture Highlights
- Clean modular structure divided by features (`watchlist`, `market`, `orders`, `holdings`, `wallet`).
- `MainScaffold` manages a unified layout with a top-level `GlobalMarketHeader`.
- Core services (like `MarketFeedService`) operate as singletons via `get_it` and feed real-time streams to their respective Blocs.
