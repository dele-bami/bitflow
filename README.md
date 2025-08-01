# BitFlow Analytics Engine (BAE)

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![Stacks](https://img.shields.io/badge/Stacks-2.1-blue.svg)](https://www.stacks.co/)
[![Clarity](https://img.shields.io/badge/Clarity-Smart%20Contract-purple.svg)](https://clarity-lang.org/)

## Overview

BitFlow Analytics Engine (BAE) is a next-generation DeFi intelligence platform that combines Bitcoin's unparalleled security with Stacks' advanced smart contract capabilities. The protocol enables sophisticated analytics, governance, and reward mechanisms for institutional-grade DeFi applications built on Bitcoin's robust foundation.

## Features

### 🔒 Advanced Staking Mechanics

- **Multi-tiered staking system** with time-weighted rewards
- **Three tier levels**: Silver (1M+ STX), Gold (5M+ STX), Platinum (10M+ STX)
- **Lock period bonuses**: Up to 1.5x multiplier for 60-day locks
- **Flexible staking**: No lock, 30-day, or 60-day options

### 🗳️ Intelligent Governance

- **Proposal-driven decision making** with weighted voting power
- **Minimum participation requirements** for proposal creation
- **Time-bound voting periods** (8-24 hours)
- **Transparent vote tallying** with public results

### 💰 Dynamic Reward Distribution

- **Automated yield generation** based on participation metrics
- **Base 5% annual reward rate** with tier-based multipliers
- **Compound reward calculations** considering lock periods and tier status
- **Real-time reward tracking** and accumulation

### 🛡️ Enterprise Security

- **Bitcoin-finalized transactions** with emergency safeguards
- **Emergency pause functionality** for contract protection
- **Cooldown periods** for unstaking operations
- **Owner-controlled administrative functions**

## Architecture

### Smart Contract Structure

```
BitFlow Analytics Engine
├── Token Definitions
│   └── ANALYTICS-TOKEN (Fungible Token)
├── Data Structures
│   ├── UserPositions (Portfolio tracking)
│   ├── StakingPositions (Stake details)
│   ├── Proposals (Governance proposals)
│   └── TierLevels (Tier configurations)
├── Core Functions
│   ├── Staking Operations
│   ├── Governance System
│   └── Administrative Controls
└── Read-Only Functions
    └── Protocol Data Access
```

### Tier System

| Tier | Minimum Stake | Reward Multiplier | Features |
|------|---------------|-------------------|----------|
| **Silver** | 1M STX | 1.0x | Basic staking |
| **Gold** | 5M STX | 1.5x | Enhanced rewards + governance |
| **Platinum** | 10M STX | 2.0x | Premium features + priority access |

### Lock Period Benefits

| Lock Period | Bonus Multiplier | Duration |
|-------------|------------------|----------|
| No Lock | 1.0x | Flexible |
| 30 Days | 1.25x | 4,320 blocks |
| 60 Days | 1.5x | 8,640 blocks |

## Getting Started

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Stacks smart contract development tool
- [Node.js](https://nodejs.org/) v16+ for testing framework
- [Stacks CLI](https://docs.stacks.co/references/stacks-cli) for deployment

### Installation

1. **Clone the repository**

   ```bash
   git clone https://github.com/dele-bami/bitflow.git
   cd bitflow
   ```

2. **Install dependencies**

   ```bash
   npm install
   ```

3. **Initialize Clarinet project**

   ```bash
   clarinet check
   ```

### Development

#### Running Tests

```bash
# Check contract syntax
clarinet check

# Run test suite
npm test
```

#### Local Development

```bash
# Start local Stacks blockchain
clarinet integrate

# Deploy to testnet
clarinet deploy --testnet
```

## Contract Interface

### Core Functions

#### Staking Operations

```clarity
;; Stake STX tokens with optional lock period
(define-public (stake-stx (amount uint) (lock-period uint)))

;; Initiate unstaking with cooldown period
(define-public (initiate-unstake (amount uint)))

;; Complete unstaking after cooldown
(define-public (complete-unstake))
```

#### Governance

```clarity
;; Create governance proposal
(define-public (create-proposal 
  (description (string-utf8 256)) 
  (voting-period uint)))

;; Vote on active proposal
(define-public (vote-on-proposal 
  (proposal-id uint) 
  (vote-for bool)))
```

#### Administrative

```clarity
;; Initialize contract (owner only)
(define-public (initialize-contract))

;; Emergency pause (owner only)
(define-public (pause-contract))

;; Resume operations (owner only)
(define-public (resume-contract))
```

### Read-Only Functions

```clarity
;; Get contract owner
(define-read-only (get-contract-owner))

;; Get total STX pool
(define-read-only (get-stx-pool))

;; Get proposal count
(define-read-only (get-proposal-count))
```

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| 1000 | `ERR-NOT-AUTHORIZED` | Insufficient permissions |
| 1001 | `ERR-INVALID-PROTOCOL` | Invalid protocol parameters |
| 1002 | `ERR-INVALID-AMOUNT` | Invalid amount specified |
| 1003 | `ERR-INSUFFICIENT-STX` | Insufficient STX balance |
| 1004 | `ERR-COOLDOWN-ACTIVE` | Cooldown period active |
| 1005 | `ERR-NO-STAKE` | No staking position found |
| 1006 | `ERR-BELOW-MINIMUM` | Below minimum stake requirement |
| 1007 | `ERR-PAUSED` | Contract operations paused |

## Usage Examples

### Staking STX

```clarity
;; Stake 5M STX with 30-day lock period
(contract-call? .bitflow stake-stx u5000000 u4320)

;; Stake 10M STX with no lock period
(contract-call? .bitflow stake-stx u10000000 u0)
```

### Creating Proposals

```clarity
;; Create governance proposal
(contract-call? .bitflow create-proposal 
  u"Increase base reward rate to 6%" 
  u1440)
```

### Voting

```clarity
;; Vote in favor of proposal #1
(contract-call? .bitflow vote-on-proposal u1 true)

;; Vote against proposal #1
(contract-call? .bitflow vote-on-proposal u1 false)
```

## Security Considerations

### Auditing

- ✅ **Access Control**: Owner-only administrative functions
- ✅ **Input Validation**: Comprehensive parameter validation
- ✅ **Emergency Controls**: Pause/resume functionality
- ✅ **Cooldown Periods**: Prevents rapid unstaking attacks
- ✅ **Overflow Protection**: Safe arithmetic operations

### Best Practices

1. **Always initialize** the contract before use
2. **Verify tier requirements** before staking
3. **Understand lock periods** and their implications
4. **Monitor cooldown periods** for unstaking
5. **Participate in governance** for protocol health

## Testing

The project includes comprehensive test coverage:

```bash
# Run all tests
npm test

# Run specific test file
npm test -- bitflow.test.ts

# Check contract validation
clarinet check
```

Test coverage includes:

- ✅ Staking operations
- ✅ Unstaking workflows
- ✅ Governance proposals
- ✅ Voting mechanisms
- ✅ Administrative functions
- ✅ Error conditions

## Deployment

### Testnet Deployment

```bash
# Deploy to Stacks testnet
clarinet deploy --testnet

# Verify deployment
clarinet console --testnet
```

### Mainnet Deployment

```bash
# Deploy to Stacks mainnet
clarinet deploy --mainnet

# Initialize contract
stx call_contract_func --mainnet initialize-contract
```

## Contributing

We welcome contributions to BitFlow Analytics Engine! Please follow these guidelines:

1. **Fork the repository**
2. **Create a feature branch** (`git checkout -b feature/amazing-feature`)
3. **Commit your changes** (`git commit -m 'Add amazing feature'`)
4. **Push to the branch** (`git push origin feature/amazing-feature`)
5. **Open a Pull Request**

### Development Guidelines

- Follow [Clarity best practices](https://book.clarity-lang.org/)
- Add comprehensive tests for new features
- Update documentation for API changes
- Ensure all tests pass before submitting

## Roadmap

### Phase 1: Core Protocol ✅

- [x] Basic staking mechanism
- [x] Tier system implementation
- [x] Governance framework

### Phase 2: Advanced Features 🚧

- [ ] Analytics token distribution
- [ ] Advanced reward calculations
- [ ] Cross-chain integrations

### Phase 3: Enterprise Features 📋

- [ ] Multi-signature governance
- [ ] Advanced analytics dashboard
- [ ] Institutional tooling

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.
