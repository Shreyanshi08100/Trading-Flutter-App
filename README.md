# 021 Trading App – Flutter

A stock trading simulation app built with Flutter as part of the 021 Flutter assignment.

The idea behind this project is to build a simple trading experience where users can track stock prices, manage watchlists, place simulated Buy/Sell orders, and monitor their portfolio — all in one place.

The app uses a locally generated mock market feed to simulate live stock price movements. There is no external backend or real trading API involved.

## Features

### 1. Watchlist

Users can create their own watchlists and keep track of the stocks they are interested in.

- Create, rename, and delete watchlists.
- Add stocks from the available list of 10 stocks.
- Remove stocks whenever needed.
- Reorder stocks using drag and drop.
- View the latest price, price change, and percentage change for each stock.
- Keep prices synchronized across different watchlists.
- Open the Buy/Sell screen by tapping on a stock.
- Save watchlists locally so they are available even after restarting the app.
- Show an empty state when a watchlist has no stocks.

### 2. Live Market Prices

The market screen displays all 10 supported stocks with continuously updating prices.

- Show the latest traded price (LTP), price change, and change percentage.
- Simulate market movements using a custom mock price feed.
- Highlight upward movements in green and downward movements in red.
- Briefly flash the price when a new update arrives.
- Allow the tick frequency to be configured for testing.
- Use the same market feed across all screens so that stock prices remain consistent.
- Keep the UI responsive even when multiple price updates arrive frequently.

### 3. Buy/Sell Orders

Users can place simulated market orders using their available wallet balance and current stock prices.

- Place Buy and Sell orders.
- Automatically select the stock when opening the ticket from Watchlist or Holdings.
- Enter the required quantity.
- Display the latest stock price while placing an order.
- Calculate the order value based on the entered quantity and current LTP.
- Check wallet balance before allowing a Buy order.
- Check available holdings before allowing a Sell order.
- Display validation messages for invalid inputs.
- Execute orders using the latest available price at the time of submission.
- Update wallet balance and holdings after a successful order.
- Maintain order history.
- Show an order confirmation after successful execution.

**Some of the validations handled:**

- Quantity cannot be zero or negative.
- Fractional quantities are not allowed.
- Buy orders cannot exceed the available wallet balance.
- Sell orders cannot exceed the quantity currently held.
- Decimal stock prices are handled carefully to avoid calculation inaccuracies.

### 4. Holdings & Portfolio

The holdings screen gives users an overview of their current investments and performance.

- Display all stocks currently held.
- Show stock symbol, quantity, average purchase price, and current LTP.
- Calculate current investment value and unrealized profit/loss.
- Display profit/loss in both rupees and percentage.
- Show a portfolio summary containing:
  - Total invested amount
  - Current portfolio value
  - Total profit/loss
  - Overall profit/loss percentage
- Sort holdings by P&L, stock symbol, or current value.
- Keep holdings updated as stock prices change.
- Remove a holding when all its shares have been sold.
- Open the Buy/Sell ticket directly from a holding.
- Display an empty state when there are no holdings.
- Save holdings locally across app restarts.

## Supported Stocks

The application currently supports these 10 stocks:

| No. | Stock Symbol |
|---|---|
| 1 | RELIANCE |
| 2 | TCS |
| 3 | INFY |
| 4 | HDFCBANK |
| 5 | ICICIBANK |
| 6 | SBIN |
| 7 | ITC |
| 8 | LT |
| 9 | BHARTIARTL |
| 10 | AXISBANK |

All stock prices are simulated. Each stock starts with an initial price, which changes continuously as the mock market feed generates new ticks.

## Tech Stack

- **Flutter:** Application development
- **Dart:** Programming language
- **Mock Market Feed:** Generates simulated live stock prices.
- **Local Storage:** Saves watchlists, holdings, wallet balance, and order history.
- **State Management:** Handles application state and live data updates.

## Project Structure

The project is organized into separate modules to keep the code readable and make it easier to maintain.

```text
lib/
├── main.dart
│
├── core/
│   ├── constants/
│   ├── theme/
│   ├── utils/
│   └── services/
│
├── data/
│   ├── models/
│   └── repositories/
│
├── features/
│   ├── market/
│   ├── watchlist/
│   ├── trading/
│   └── holdings/
│
└── shared/
    ├── widgets/
    └── components/
```

## Market Data & Price Updates

One of the important parts of this assignment is handling price updates consistently across the application.

The mock market feed is responsible for generating and maintaining the latest price for each stock.

- Each stock is identified by its symbol.
- Price updates are shared across Market, Watchlist, Trading, and Holdings.
- All screens receive the latest available price from the same feed.
- Updates are handled without unnecessarily rebuilding the entire screen.
- Stock subscriptions are managed so that removed or reordered watchlist items do not display incorrect prices.
- The tick frequency can be increased to check how the application performs under heavier updates.

## Financial Calculations

The following calculations are used throughout the application:

| Calculation | Formula |
|---|---|
| Price Change | Current LTP - Previous Close |
| Change % | (Price Change / Previous Close) × 100 |
| Order Value | Quantity × LTP at Submission |
| Current Value | Quantity × Current LTP |
| Profit/Loss | Current Value - Invested Value |
| P&L % | (P&L / Invested Value) × 100 |

For multiple Buy orders of the same stock, the average purchase price is calculated using the weighted average cost method.

Care is taken with decimal calculations to avoid visible floating-point precision issues in financial values.

## Getting Started

### Prerequisites

Before running the project, make sure you have:

- Flutter SDK (Stable channel)
- Dart SDK
- Android Studio or VS Code
- Android Emulator or iOS Simulator, or a physical device

### Running the Project

**1. Clone the repository**

```bash
git clone https://github.com/Shreyanshi08100/Trading-Flutter-App
```

**2. Open the project directory**

```bash
cd trading_app
```

**3. Get Flutter dependencies**

```bash
flutter pub get
```

**4. Run the application**

```bash
flutter run
```

That's it! No backend setup, API keys, or additional server configuration is required.

## Testing & Scenarios

The following scenarios are useful for checking the main application flows:

| Feature | Scenario | Expected Behaviour |
|---|---|---|
| Watchlist | Restart the app | Previously created watchlists should be restored |
| Watchlist | Reorder stocks during price updates | Prices should remain mapped to the correct stock |
| Watchlist | Remove a stock | The stock should disappear and no longer receive row updates |
| Watchlist | Add the same stock to two watchlists | Both should show the same LTP |
| Market | Increase tick frequency | UI should remain smooth and responsive |
| Market | Navigate between screens | Latest prices should be available |
| Trading | Place a Buy order | Wallet and holdings should be updated |
| Trading | Buy without sufficient balance | Order should be rejected |
| Trading | Sell more shares than held | Order should be rejected |
| Trading | Enter invalid quantity | Validation should prevent submission |
| Holdings | Buy the same stock again | Quantity and average cost should be recalculated |
| Holdings | Sell all available shares | Stock should be removed from holdings |
| Holdings | Receive new price updates | P&L and portfolio summary should be updated |
| Holdings | Change sorting | Holdings should follow the selected sorting option |

## Data Persistence

The following information is stored locally:

- Created watchlists and their stock ordering.
- Available wallet balance.
- Stock holdings and average purchase prices.
- Executed order history.

Stock prices themselves are generated by the mock market feed and do not need to be saved between app launches.