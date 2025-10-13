# ☀️🌧️ Weather Derivatives Marketplace

A decentralized marketplace for weather derivative contracts on the Stacks blockchain. Farmers and speculators can create and trade weather-based insurance contracts that automatically pay out based on oracle weather data.

## 🌟 Features

- **🚜 Farmer Protection**: Create weather insurance contracts to hedge against adverse weather
- **📈 Speculation**: Buy contracts to bet on weather outcomes
- **🤖 Oracle Integration**: Automated payouts based on real weather data
- **💰 Built-in Wallet**: Deposit/withdraw STX for trading
- **⏰ Time-based Expiry**: Contracts automatically expire after specified duration

## 🛠️ Contract Functions

### Core Trading Functions

#### `create-contract`
Create a new weather derivative contract.
```clarity
(create-contract weather-type threshold-value payout-amount duration-blocks premium)
```
- `weather-type`: Type of weather data (e.g. "rainfall", "temperature")
- `threshold-value`: Weather threshold for payout trigger
- `payout-amount`: Amount paid if threshold is met
- `duration-blocks`: Contract duration in blocks
- `premium`: Cost for buyers to purchase the contract

#### `buy-contract`
Purchase an existing weather contract.
```clarity
(buy-contract contract-id)
```

#### `settle-contract`
Settle an expired contract based on oracle data.
```clarity
(settle-contract contract-id)
```

### 💳 Wallet Functions

#### `deposit`
Deposit STX to your contract balance.
```clarity
(deposit amount)
```

#### `withdraw`
Withdraw STX from your contract balance.
```clarity
(withdraw amount)
```

### 🔮 Oracle Functions

#### `submit-oracle-data`
Submit weather data (oracle only).
```clarity
(submit-oracle-data weather-type value)
```

#### `set-oracle-address`
Update oracle address (owner only).
```clarity
(set-oracle-address new-oracle)
```

### 📊 Read-Only Functions

- `get-contract`: Get contract details
- `get-user-balance`: Check user's balance
- `get-oracle-data`: Get weather data for specific type/block
- `get-contract-count`: Total number of contracts
- `get-oracle-address`: Current oracle address

## 🚀 Usage Examples

### Creating a Rainfall Insurance Contract
```clarity
(create-contract "rainfall" u100 u1000 u144 u50)
```
Creates a contract that pays 1000 STX if rainfall exceeds 100mm, expires in 144 blocks, costs 50 STX premium.

### Buying Weather Insurance
1. First deposit funds: `(deposit u100)`
2. Buy contract: `(buy-contract u0)`
3. Wait for expiry and settlement

### Oracle Data Submission
```clarity
(submit-oracle-data "rainfall" u150)
```
Reports 150mm of rainfall for automatic contract settlement.

## 🏗️ Contract Architecture

The contract uses several key data structures:
- **Contracts Map**: Stores all weather derivative details
- **User Balances**: Internal STX balance tracking
- **Oracle Data**: Weather measurements by type and block

## 🔐 Security Features

- Owner-only oracle management
- Balance validation for all transfers
- Contract expiry enforcement
- Single settlement per contract

## 📦 Installation

1. Clone this repository
2. Install Clarinet: `npm install -g @hirosystems/clarinet-cli`
3. Deploy: `clarinet deploy`

## 🧪 Testing

Run the test suite with:
```bash
clarinet test
```

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Submit a pull request

## 📄 License

MIT License - see LICENSE file for details.

---

Built with ❤️ for the Stacks ecosystem 🟠
