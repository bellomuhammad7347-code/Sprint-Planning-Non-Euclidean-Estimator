# Sprint Planning Non-Euclidean Estimator

A revolutionary approach to sprint planning that embraces the chaotic nature of software estimation through non-Euclidean geometry.

## Overview

The Sprint Planning Non-Euclidean Estimator is a blockchain-based smart contract system that maps story points onto a geometry where traditional arithmetic rules don't apply. In this system, 3+5=13, perfectly capturing the reality of software estimation where simple tasks mysteriously compound into complex endeavors.

## Description

Maps story points onto a geometry where 3+5=13, reflecting the true nature of sprint planning where effort estimates follow non-linear, unpredictable patterns.

## Smart Contracts

### 1. fibonacci-unstabilizer

The `fibonacci-unstabilizer` contract implements a dynamic Fibonacci sequence that shifts every other refinement session. This contract:

- Maintains story point estimates using a modified Fibonacci sequence
- Automatically adjusts the sequence baseline during planning sessions
- Tracks refinement cycles and applies geometric transformations
- Ensures estimates remain appropriately unpredictable yet bounded

**Key Features:**
- Dynamic sequence shifting based on refinement count
- Non-linear story point arithmetic
- Historical tracking of estimate mutations
- Automated complexity amplification

### 2. carryover-condenser

The `carryover-condenser` contract handles the inevitable accumulation of incomplete work by compressing all carryover items into a single mega-ticket that exists in perpetual backlog limbo.

**Key Features:**
- Aggregates multiple carryover tickets into unified entities
- Applies exponential complexity weights to merged items
- Maintains immutable history of condensed work
- Prevents carryover tickets from individual completion

## Technical Architecture

This project uses Clarity smart contracts deployed on the Stacks blockchain, providing:

- Transparent and immutable sprint planning rules
- Decentralized consensus on story point values
- Cryptographic proof of estimation history
- On-chain governance for planning ceremonies

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity runtime packaged as a CLI
- Node.js and npm (for testing)
- Git

### Setup

```bash
# Clone the repository
git clone <repository-url>
cd Sprint-Planning-Non-Euclidean-Estimator

# Install dependencies
npm install

# Verify contract syntax
clarinet check

# Run tests
npm test
```

## Usage

### Contract Deployment

```bash
# Check contracts
clarinet check

# Run in console
clarinet console

# Deploy to testnet
clarinet deploy --testnet
```

### Interacting with Contracts

#### fibonacci-unstabilizer

```clarity
;; Estimate a story with non-Euclidean points
(contract-call? .fibonacci-unstabilizer estimate-story u5 "Add login button")

;; Trigger refinement shift
(contract-call? .fibonacci-unstabilizer trigger-refinement)

;; Query current sequence state
(contract-call? .fibonacci-unstabilizer get-current-sequence)
```

#### carryover-condenser

```clarity
;; Add item to carryover
(contract-call? .carryover-condenser add-carryover "Incomplete feature" u8)

;; Condense all carryovers
(contract-call? .carryover-condenser condense-carryovers)

;; View mega-ticket
(contract-call? .carryover-condenser get-mega-ticket)
```

## Development

### Project Structure

```
Sprint-Planning-Non-Euclidean-Estimator/
├── contracts/
│   ├── fibonacci-unstabilizer.clar
│   └── carryover-condenser.clar
├── tests/
│   ├── fibonacci-unstabilizer.test.ts
│   └── carryover-condenser.test.ts
├── settings/
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── Clarinet.toml
├── package.json
└── README.md
```

### Testing

```bash
# Run all tests
npm test

# Run specific contract tests
npm test fibonacci-unstabilizer

# Check contract syntax
clarinet check
```

## Mathematical Foundation

The Non-Euclidean Estimator operates on these principles:

1. **Hyperbolic Addition**: Story points combine according to hyperbolic geometry, where parallel estimation lines diverge exponentially
2. **Refinement Curvature**: Each planning session introduces curvature to the estimation space
3. **Carryover Compression**: Incomplete work experiences gravitational collapse into a singular point of infinite complexity

## Philosophical Approach

This system acknowledges fundamental truths about software estimation:

- Simple tasks mysteriously expand during implementation
- Multiple small items combine into something larger than their sum
- Carryover work accumulates into insurmountable technical debt
- The Fibonacci sequence is arbitrary and should shift unexpectedly

## Contributing

Contributions are welcome! Please ensure:

- All contracts pass `clarinet check`
- Tests are included for new functionality
- Code follows Clarity best practices
- Documentation is updated accordingly

## License

MIT License - See LICENSE file for details

## Acknowledgments

Built with Clarity and Clarinet on the Stacks blockchain. Inspired by the universal developer experience of watching estimates derail spectacularly.

## Support

For issues, questions, or existential crises about sprint planning, please open an issue on GitHub.

---

*"In non-Euclidean sprint planning, the story points choose you."*
