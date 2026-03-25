# Estimations Confidence Inflation Pump

## Overview

The **Estimations Confidence Inflation Pump** is a blockchain-based system built on Stacks that converts wild guesses into seemingly precise Fibonacci numbers with false confidence. This satirical yet functional smart contract suite helps development teams manage estimation inflation and scope creep through transparent, immutable tracking.

## Project Description

This project implements a decentralized estimation management system that:
- Converts rough estimates into Fibonacci-based story points with artificially inflated confidence
- Tracks scope creep through blockchain-verified amnesia induction
- Calculates buffer time evaporation with mathematical precision
- Provides transparent audit trails for all estimation modifications

## Architecture

### Smart Contracts

The system consists of two core contracts:

#### 1. Scope Creep Amnesia Inducer
**Purpose**: Helps you forget about edge cases until day 4 of a 5-day sprint

**Key Features**:
- Edge case registration and tracking
- Sprint day management
- Automated amnesia triggers based on sprint timeline
- Memory recovery mechanisms
- Historical scope change logging

#### 2. Buffer Time Evaporation Calculator
**Purpose**: Predicts exactly when your 2-day buffer becomes negative hours

**Key Features**:
- Buffer time allocation and tracking
- Real-time evaporation rate calculation
- Predictive analytics for buffer depletion
- Emergency buffer management
- Time deficit forecasting

## Technical Stack

- **Language**: Clarity
- **Blockchain**: Stacks
- **Development Tool**: Clarinet
- **Testing Framework**: Vitest

## Getting Started

### Prerequisites

- [Clarinet](https://docs.hiro.so/clarinet) installed
- Node.js and npm
- Git

### Installation

1. Clone the repository:
```bash
git clone <repository-url>
cd Estimations-Confidence-Inflation-Pump
```

2. Install dependencies:
```bash
npm install
```

3. Check contract syntax:
```bash
clarinet check
```

### Development

Create new contracts:
```bash
clarinet contract new <contract-name>
```

Run tests:
```bash
npm test
```

## Contract Specifications

### Data Structures

Both contracts utilize:
- **Maps**: For efficient key-value storage
- **Variables**: For global state management
- **Lists**: For historical tracking

### Core Functions

Each contract implements:
- **Read-only functions**: For querying state without transactions
- **Public functions**: For state-modifying operations
- **Private functions**: For internal logic encapsulation

## Use Cases

### For Development Teams
- Track estimation accuracy over time
- Identify patterns in scope creep
- Improve sprint planning with historical data

### For Project Managers
- Monitor buffer time consumption
- Predict project timeline risks
- Generate transparent reports for stakeholders

### For Stakeholders
- Verify estimation methodologies
- Audit scope changes
- Review project health metrics

## Security Considerations

- All state changes are immutable and auditable
- Authorization checks prevent unauthorized modifications
- Data validation ensures integrity
- Error handling prevents invalid states

## Testing

The project includes comprehensive test coverage:
- Unit tests for individual functions
- Integration tests for contract interactions
- Edge case validation
- Performance benchmarks

Run tests with:
```bash
clarinet test
```

## Contributing

Contributions are welcome! Please follow these guidelines:
1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure all tests pass
5. Submit a pull request

## License

This project is licensed under the MIT License.

## Disclaimer

This project is a satirical take on software estimation challenges. While functional, it's designed to highlight common issues in project management with humor and blockchain transparency.

## Contact

For questions or suggestions, please open an issue on GitHub.

## Acknowledgments

Built with Clarinet and the Stacks blockchain ecosystem.

---

**Remember**: All estimates are wrong, but some are useful. This contract makes them transparently wrong! 📊
