# Stable Sphere 🌟

**A Yield-Generating Sweepstakes with Principal Protection on Stacks Blockchain**

Stable Sphere is a decentralized sweepstakes platform built on the Stacks blockchain that allows users to participate in yield-generating competitions while maintaining complete principal protection. Users never lose their initial investment - they can only win additional rewards from the collective yield generated.

## 🎯 Key Features

### 🛡️ Principal Protection
- **100% Deposit Security**: All user deposits are fully protected and can be withdrawn at any time after a round ends
- **No Loss Guarantee**: Users can never lose their initial STX investment
- **Transparent Withdrawals**: Simple one-click withdrawal of original deposits

### 💰 Yield Generation
- **Collective Yield Pool**: Deposits generate yield based on time and amount deposited
- **Fair Distribution**: Generated yield is distributed as prizes to round winners
- **Configurable Rates**: Yield rates can be adjusted by contract administrators

### 🎲 Fair Sweepstakes
- **Ticket-Based System**: 1 ticket per STX deposited for proportional winning chances
- **Transparent Selection**: Winner selection based on verifiable blockchain data
- **Multiple Rounds**: Continuous rounds with flexible durations

### 📊 On-Chain Reputation
- **Permanent Records**: All participation tracked permanently on-chain
- **Reputation Scoring**: Dynamic scoring based on deposits, participation, and wins
- **Verifiable History**: Complete transparency of user activity and standings

## 📋 Contract Overview

### Core Components

#### Round Management
```clarity
- start-new-round(duration): Create new sweepstakes round
- end-round(round-id): Conclude round and calculate prizes
- Current round tracking with start/end blocks
```

#### User Participation
```clarity
- enter-sweepstakes(amount): Deposit STX to participate
- withdraw-principal(round-id): Retrieve original deposit
- Automatic ticket allocation based on deposit size
```

#### Reputation System
```clarity
- Tracks total deposits, participation count, and wins
- Dynamic reputation scoring algorithm
- Permanent on-chain storage of user statistics
```

## 🚀 Getting Started

### Prerequisites
- [Clarinet](https://docs.hiro.so/stacks/clarinet) installed
- Stacks wallet with STX tokens
- Basic understanding of Stacks blockchain

### Installation

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd stable-sphere
   ```

2. **Initialize Clarinet project**
   ```bash
   clarinet new stable-sphere
   cd stable-sphere
   ```

3. **Add the contract**
   ```bash
   # Copy the contract to contracts/stable-sphere.clar
   clarinet check
   ```

4. **Run tests**
   ```bash
   npm install
   npm test
   ```

### Deployment

1. **Local testnet**
   ```bash
   clarinet integrate
   ```

2. **Stacks testnet**
   ```bash
   clarinet deploy --testnet
   ```

3. **Stacks mainnet**
   ```bash
   clarinet deploy --mainnet
   ```

## 💼 Contract Functions

### Public Functions

#### `start-new-round(duration: uint)`
**Admin Only**: Creates a new sweepstakes round
- `duration`: Length of round in blocks
- Returns: New round ID
- **Access**: Contract owner only

#### `enter-sweepstakes(amount: uint)`
**User Function**: Enter current round with STX deposit
- `amount`: STX to deposit (minimum 1 STX)
- Returns: Number of tickets received
- **Requirements**: 
  - Minimum deposit met
  - Round is active
  - User hasn't already entered current round

#### `withdraw-principal(round-id: uint)`
**User Function**: Withdraw original deposit after round ends
- `round-id`: ID of completed round
- Returns: Amount withdrawn
- **Requirements**: Round must be completed

#### `end-round(round-id: uint)`
**Admin Only**: Conclude round and calculate prizes
- `round-id`: Round to end
- Returns: Total yield generated
- **Access**: Contract owner only

#### `update-yield-rate(new-rate: uint)`
**Admin Only**: Update yield generation rate
- `new-rate`: New rate in basis points (e.g., 500 = 5%)
- **Access**: Contract owner only

### Read-Only Functions

#### `get-user-reputation(user: principal)`
Get user's reputation statistics
- Returns: `{ total-deposits, rounds-participated, rounds-won, reputation-score }`

#### `get-round-info(round-id: uint)`
Get detailed round information
- Returns: Complete round data including deposits, winner, prize

#### `get-user-deposit(user: principal, round-id: uint)`
Get user's deposit for specific round
- Returns: `{ amount, block-height, tickets }`

#### `get-current-round()`
Get current active round ID

#### `get-treasury-balance()`
Get total contract treasury balance

## 📊 Reputation System

### Scoring Algorithm
```
Reputation Score = Deposit Score + Participation Score + Win Score

Where:
- Deposit Score = Total STX Deposited ÷ 1,000,000
- Participation Score = Rounds Participated × 10
- Win Score = Rounds Won × 50
```

### Benefits of High Reputation
- On-chain credibility verification
- Historical performance tracking
- Potential future governance rights
- Enhanced platform standing

## 🔒 Security Features

### Smart Contract Security
- **Access Controls**: Admin functions restricted to contract owner
- **Input Validation**: Comprehensive validation on all user inputs
- **Integer Overflow Protection**: Safe arithmetic operations
- **Error Handling**: Descriptive error codes for debugging

### Economic Security
- **Principal Protection**: Mathematical guarantee of deposit safety
- **Yield Source Transparency**: Clear yield calculation methodology
- **Treasury Management**: Isolated fund management

### Common Error Codes
```
u100: Owner-only access violation
u101: Resource not found
u102: Insufficient balance
u103: Invalid amount
u104: Round not active
u105: Already entered current round
u106: Round has ended
```

## 📈 Economic Model

### Yield Generation
- **Base Rate**: 5% annually (configurable)
- **Time-Based**: Yield accrues based on deposit duration
- **Block-Based Calculation**: Uses Stacks block time (~10 minutes)

### Prize Distribution
- **Winner Takes Yield**: Round winner receives all generated yield
- **Principal Returns**: All participants get deposits back
- **No Platform Fees**: 100% of yield goes to winners

### Example Scenario
```
Round Parameters:
- Duration: 1,440 blocks (~10 days)
- Total Deposits: 100 STX
- Yield Rate: 5% annually

Calculation:
- Annual Yield: 100 × 0.05 = 5 STX
- Block Yield: 5 ÷ 52,560 = ~0.000095 STX per block
- Total Yield: 0.000095 × 1,440 = ~0.137 STX

Result:
- Winner receives: ~0.137 STX prize
- All participants: Withdraw full original deposits
```

## 🧪 Testing

### Test Coverage
- Unit tests for all public functions
- Integration tests for complete round cycles
- Edge case testing for security scenarios
- Gas optimization tests

### Running Tests
```bash
# Run all tests
npm test

# Run specific test file
npm test tests/stable-sphere-test.ts

# Run with coverage
npm run test:coverage
```

## 🔄 Development Roadmap

### Phase 1 (Current)
- ✅ Core sweepstakes functionality
- ✅ Principal protection mechanism
- ✅ Basic reputation system
- ✅ Round management

### Phase 2 (Planned)
- [ ] Enhanced randomness with VRF
- [ ] Multi-token support (SIP-10 tokens)
- [ ] Governance token distribution
- [ ] Advanced yield strategies

### Phase 3 (Future)
- [ ] Cross-chain integration
- [ ] NFT prizes and rewards
- [ ] Social features and leaderboards
- [ ] Mobile application interface

## 🤝 Contributing

We welcome contributions! Please see our [Contributing Guidelines](CONTRIBUTING.md) for details.

### Development Setup
```bash
# Fork the repository
git clone <your-fork>
cd stable-sphere

# Install dependencies
npm install

# Run development environment
clarinet integrate
```

### Code Style
- Follow Clarity best practices
- Add comprehensive comments
- Include tests for new features
- Update documentation

## 📜 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.
