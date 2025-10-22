# CarbonNeg

A Clarity smart contract for tracking, verifying, and trading carbon removal credits from various negative emissions technologies on the Stacks blockchain.

## Overview

CarbonNeg is a decentralized platform for managing carbon removal projects and their associated credits. The contract supports multiple carbon removal technologies including Direct Air Capture (DAC), mineralization, biochar, ocean alkalinity enhancement, and enhanced weathering. It provides a complete framework for project registration, third-party verification, credit issuance, and permanent retirement of carbon credits.

## Features

- **Project Registration**: Register carbon removal projects with detailed metadata including technology type, location, and ownership
- **Multi-Technology Support**: Support for five different carbon removal technologies:
  - Direct Air Capture (DAC)
  - Mineralization
  - Biochar
  - Ocean Alkalinity Enhancement
  - Enhanced Weathering
- **Verification System**: Authorized verifiers can validate carbon removal claims and mint corresponding credits
- **Fungible Token Credits**: Carbon Removal Credits (CRC) as tradeable fungible tokens
- **Credit Transfer**: Transfer credits between principals with optional memo support
- **Credit Retirement**: Permanently remove credits from circulation with documented reasoning
- **Project Management**: Project owners can update removal data and activate/deactivate projects
- **Verifier Authorization**: Contract owner controls who can verify carbon removal claims
- **Global Statistics**: Track total projects, carbon removed, and verified credits
- **Transparent Records**: All verifications and retirements are permanently recorded on-chain

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity (Version 3)
- **Token Standard**: Fungible Token (FT)
- **Token Name**: Carbon Removal Credit (CRC)
- **Contract Version**: 1.0.0

### Contract Architecture

The contract uses the following data structures:

- **Fungible Token**: `carbon-removal-credit` for tradeable carbon credits
- **Projects Map**: Stores project metadata, ownership, and statistics
- **Authorized Verifiers Map**: Tracks authorized third-party verifiers
- **Verification Records Map**: Records all verification events with metadata
- **Credit Retirements Map**: Tracks permanently retired credits
- **Global Variables**: Counters and statistics for projects, credits, and retirements

### Technology Types

The contract supports the following carbon removal technologies:

| Type ID | Technology                        |
|---------|-----------------------------------|
| 1       | Direct Air Capture                |
| 2       | Mineralization                    |
| 3       | Biochar                          |
| 4       | Ocean Alkalinity Enhancement     |
| 5       | Enhanced Weathering              |

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity development environment
- [Node.js](https://nodejs.org/) (v14 or higher)

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd CarbonNeg
```

2. Navigate to the contract directory:
```bash
cd CarbonNeg_contract
```

3. Install dependencies:
```bash
npm install
```

4. Verify the contract:
```bash
clarinet check
```

5. Run tests (if available):
```bash
clarinet test
```

## Usage Examples

### Register a Carbon Removal Project

```clarity
;; Register a Direct Air Capture project
(contract-call? .CarbonNeg register-project
  "ClimateWorks DAC Facility"
  u1
  "Iceland")
```

### Authorize a Verifier

```clarity
;; Contract owner authorizes a verifier
(contract-call? .CarbonNeg authorize-verifier 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

### Verify Carbon Removal and Mint Credits

```clarity
;; Verifier validates 1000 tonnes of CO2 removal
(contract-call? .CarbonNeg verify-and-mint
  u1
  u1000
  "Third-party verification completed on 2024-01-15. Lab analysis confirms 1000t CO2 captured.")
```

### Update Project Removal Data

```clarity
;; Project owner reports additional carbon removal
(contract-call? .CarbonNeg update-removal-data u1 u500)
```

### Transfer Credits

```clarity
;; Transfer 100 credits to another address
(contract-call? .CarbonNeg transfer
  u100
  tx-sender
  'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7
  none)
```

### Retire Credits

```clarity
;; Permanently retire 50 credits for carbon neutrality claims
(contract-call? .CarbonNeg retire-credits
  u50
  u1
  "Corporate carbon neutrality commitment for Q1 2024")
```

### Query Project Information

```clarity
;; Get project details
(contract-call? .CarbonNeg get-project u1)

;; Get credit balance
(contract-call? .CarbonNeg get-balance 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)

;; Get global statistics
(contract-call? .CarbonNeg get-global-stats)
```

## Contract Functions Documentation

### Public Functions

#### register-project
```clarity
(define-public (register-project (name (string-ascii 100)) (tech-type uint) (location (string-ascii 100))))
```
Registers a new carbon removal project. Returns the project ID.

**Parameters:**
- `name`: Project name (max 100 characters)
- `tech-type`: Technology type ID (1-5)
- `location`: Project location (max 100 characters)

**Returns:** `(ok uint)` with project ID or error

**Errors:**
- `err-invalid-tech-type` (u108): Invalid technology type

---

#### authorize-verifier
```clarity
(define-public (authorize-verifier (verifier principal)))
```
Authorizes a principal to verify carbon removal claims. Contract owner only.

**Parameters:**
- `verifier`: Principal address to authorize

**Returns:** `(ok bool)`

**Errors:**
- `err-owner-only` (u100): Caller is not contract owner

---

#### revoke-verifier
```clarity
(define-public (revoke-verifier (verifier principal)))
```
Revokes verifier authorization. Contract owner only.

**Parameters:**
- `verifier`: Principal address to revoke

**Returns:** `(ok bool)`

**Errors:**
- `err-owner-only` (u100): Caller is not contract owner

---

#### verify-and-mint
```clarity
(define-public (verify-and-mint (project-id uint) (amount uint) (metadata (string-ascii 256))))
```
Verifies carbon removal and mints credits to project owner. Authorized verifiers only.

**Parameters:**
- `project-id`: Target project ID
- `amount`: Amount of CO2 removed (in tonnes or custom unit)
- `metadata`: Verification metadata/notes (max 256 characters)

**Returns:** `(ok uint)` with verification ID

**Errors:**
- `err-not-authorized` (u101): Caller is not authorized verifier
- `err-project-not-found` (u103): Project does not exist
- `err-project-not-active` (u104): Project is deactivated
- `err-invalid-amount` (u102): Amount is zero or negative

---

#### update-removal-data
```clarity
(define-public (update-removal-data (project-id uint) (additional-amount uint)))
```
Updates project's total carbon removal data. Project owner only.

**Parameters:**
- `project-id`: Target project ID
- `additional-amount`: Additional carbon removed to add to total

**Returns:** `(ok bool)`

**Errors:**
- `err-not-authorized` (u101): Caller is not project owner
- `err-project-not-found` (u103): Project does not exist
- `err-invalid-amount` (u102): Amount is zero or negative

---

#### transfer
```clarity
(define-public (transfer (amount uint) (sender principal) (recipient principal) (memo (optional (buff 34)))))
```
Transfers carbon credits between principals.

**Parameters:**
- `amount`: Number of credits to transfer
- `sender`: Sending principal (must be tx-sender)
- `recipient`: Receiving principal
- `memo`: Optional transfer memo (max 34 bytes)

**Returns:** `(ok bool)`

**Errors:**
- `err-not-authorized` (u101): Sender is not tx-sender
- `err-invalid-amount` (u102): Amount is zero or negative
- `err-insufficient-balance` (u105): Insufficient credits

---

#### retire-credits
```clarity
(define-public (retire-credits (amount uint) (project-id uint) (reason (string-ascii 256))))
```
Permanently burns credits and records retirement.

**Parameters:**
- `amount`: Number of credits to retire
- `project-id`: Associated project ID
- `reason`: Reason for retirement (max 256 characters)

**Returns:** `(ok uint)` with retirement ID

**Errors:**
- `err-invalid-amount` (u102): Amount is zero or negative
- `err-project-not-found` (u103): Project does not exist
- `err-insufficient-balance` (u105): Insufficient credits

---

#### deactivate-project
```clarity
(define-public (deactivate-project (project-id uint)))
```
Deactivates a project, preventing new verifications. Project owner only.

**Parameters:**
- `project-id`: Target project ID

**Returns:** `(ok bool)`

**Errors:**
- `err-not-authorized` (u101): Caller is not project owner
- `err-project-not-found` (u103): Project does not exist

---

#### reactivate-project
```clarity
(define-public (reactivate-project (project-id uint)))
```
Reactivates a deactivated project. Project owner only.

**Parameters:**
- `project-id`: Target project ID

**Returns:** `(ok bool)`

**Errors:**
- `err-not-authorized` (u101): Caller is not project owner
- `err-project-not-found` (u103): Project does not exist

---

### Read-Only Functions

#### get-project
```clarity
(define-read-only (get-project (project-id uint)))
```
Returns project details including owner, name, technology type, location, and statistics.

---

#### get-verification
```clarity
(define-read-only (get-verification (project-id uint) (verification-id uint)))
```
Returns verification record details including verifier, amount, timestamp, and metadata.

---

#### get-retirement
```clarity
(define-read-only (get-retirement (retirement-id uint)))
```
Returns retirement record details including retiree, amount, project, timestamp, and reason.

---

#### is-authorized-verifier
```clarity
(define-read-only (is-authorized-verifier (verifier principal)))
```
Checks if a principal is an authorized verifier.

---

#### get-balance
```clarity
(define-read-only (get-balance (account principal)))
```
Returns the credit balance for a given principal.

---

#### get-total-supply
```clarity
(define-read-only (get-total-supply))
```
Returns the total supply of credits in circulation.

---

#### get-global-stats
```clarity
(define-read-only (get-global-stats))
```
Returns global statistics including total projects, total carbon removed, total verified credits, and total supply.

---

#### get-contract-owner
```clarity
(define-read-only (get-contract-owner))
```
Returns the contract owner principal.

---

#### get-tech-type-name
```clarity
(define-read-only (get-tech-type-name (tech-type uint)))
```
Returns the human-readable name for a technology type ID.

---

## Deployment Guide

### Local Development (Devnet)

1. Start the Clarinet console:
```bash
clarinet console
```

2. Deploy the contract:
```clarity
::deploy_contract CarbonNeg
```

3. Interact with the contract using the console

### Testnet Deployment

1. Configure your testnet settings in `settings/Testnet.toml`

2. Deploy using Clarinet:
```bash
clarinet deployments apply -p testnet
```

3. Verify deployment on Stacks Explorer

### Mainnet Deployment

1. Review and test thoroughly on testnet

2. Configure mainnet settings in `settings/Mainnet.toml`

3. Deploy to mainnet:
```bash
clarinet deployments apply -p mainnet
```

4. Verify contract deployment on Stacks Explorer

## Security Notes

### Access Control

- **Contract Owner**: Has exclusive rights to authorize/revoke verifiers
- **Project Owners**: Can update their project data and activate/deactivate projects
- **Authorized Verifiers**: Can verify carbon removal and mint credits
- **Credit Holders**: Can transfer and retire their credits

### Best Practices

1. **Verifier Authorization**: Only authorize reputable third-party verifiers with proven expertise in carbon removal verification

2. **Project Validation**: Verify project legitimacy before authorizing credit minting

3. **Credit Retirement**: Retired credits are permanently burned and cannot be recovered

4. **Transfer Safety**: Always verify recipient addresses before transferring credits

5. **Metadata Accuracy**: Include comprehensive verification metadata for transparency and auditability

6. **Amount Units**: Establish clear unit standards (e.g., tonnes of CO2) across all projects

### Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | err-owner-only | Action requires contract owner |
| u101 | err-not-authorized | Caller not authorized for action |
| u102 | err-invalid-amount | Amount is zero or negative |
| u103 | err-project-not-found | Project does not exist |
| u104 | err-project-not-active | Project is deactivated |
| u105 | err-insufficient-balance | Insufficient credit balance |
| u106 | err-already-verified | Already verified |
| u107 | err-not-verified | Not yet verified |
| u108 | err-invalid-tech-type | Invalid technology type |

### Known Limitations

1. **Project Deletion**: Projects cannot be deleted, only deactivated
2. **Verifier History**: Previous verifications remain valid after verifier revocation
3. **Credit Fungibility**: All credits are fungible regardless of source project or technology
4. **Metadata Storage**: Limited to on-chain strings (100-256 characters)

## Contributing

Contributions are welcome! Please follow these guidelines:

1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure all tests pass with `clarinet test`
5. Submit a pull request with a clear description

## License

This project is provided as-is for carbon removal credit management on the Stacks blockchain.

## Support

For questions, issues, or feature requests, please open an issue on the repository.

## Acknowledgments

Built with Clarity on the Stacks blockchain to support transparent and verifiable carbon removal initiatives worldwide.
