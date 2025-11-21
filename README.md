# GrowthMint

A decentralized food innovation protocol built on the Stacks blockchain that mints synthetic tokens to track and incentivize breakthroughs in vertical farming, lab-grown meat, cellular agriculture, and food technology.

## Overview

GrowthMint (GRWT) is a SIP-010 compliant fungible token protocol designed to tokenize food innovation milestones. The contract enables authorized minters to register food technology breakthroughs across four key categories, automatically minting tokens as rewards for innovation contributions. This creates a transparent, blockchain-based record of progress in sustainable food systems while incentivizing research and development.

## Features

- **SIP-010 Fungible Token Standard**: Full compliance with Stacks token standard for seamless ecosystem integration
- **Innovation Categories**: Four distinct tracking categories for food technology advancements
  - Vertical Farming (Category 1)
  - Lab-Grown Meat (Category 2)
  - Cellular Agriculture (Category 3)
  - Food Tech (Category 4)
- **Innovation Registration**: Permanent on-chain record of food technology breakthroughs
- **Automated Token Minting**: Tokens are automatically minted when innovations are registered
- **Authorization System**: Role-based access control for minting permissions
- **Category Analytics**: Track total tokens minted per innovation category
- **User Contribution Tracking**: Monitor individual contributions across all categories
- **Token Burning**: Optional deflationary mechanism for token holders
- **Transfer Functionality**: Standard token transfer with optional memo support

## Technical Specifications

**Token Details:**
- Name: GrowthMint Token
- Symbol: GRWT
- Decimals: 6
- Blockchain: Stacks
- Language: Clarity (Version 3)
- Standard: SIP-010 Fungible Token

**Contract Architecture:**
- Fungible token implementation with custom minting logic
- Role-based authorization for innovation registration
- Comprehensive data tracking for innovations, categories, and user contributions
- Event emission for all major contract actions

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) (v1.0.0 or higher)
- [Node.js](https://nodejs.org/) (v16 or higher)
- [Stacks Wallet](https://www.hiro.so/wallet) for deployment

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd GrowthMint
```

2. Navigate to the contract directory:
```bash
cd GrowthMint_contract
```

3. Install dependencies:
```bash
npm install
```

4. Check contract syntax:
```bash
clarinet check
```

5. Run tests:
```bash
clarinet test
```

## Usage Examples

### Reading Token Information

```clarity
;; Get token name
(contract-call? .GrowthMint get-name)
;; Returns: (ok "GrowthMint Token")

;; Get token symbol
(contract-call? .GrowthMint get-symbol)
;; Returns: (ok "GRWT")

;; Get token decimals
(contract-call? .GrowthMint get-decimals)
;; Returns: (ok u6)

;; Get total supply
(contract-call? .GrowthMint get-total-supply)
;; Returns: (ok u<total-supply>)

;; Get balance of an account
(contract-call? .GrowthMint get-balance 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
;; Returns: (ok u<balance>)
```

### Registering Innovations

```clarity
;; Register a vertical farming innovation (mints to caller)
(contract-call? .GrowthMint register-innovation
    u1 ;; CATEGORY_VERTICAL_FARMING
    u"Automated LED Spectrum Optimization System"
    u1000000) ;; 1 GRWT token (with 6 decimals)

;; Register a lab-grown meat innovation for a specific recipient
(contract-call? .GrowthMint mint-to-recipient
    'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM
    u2 ;; CATEGORY_LAB_GROWN_MEAT
    u"Cell Culture Efficiency Breakthrough"
    u5000000) ;; 5 GRWT tokens
```

### Querying Innovations

```clarity
;; Get specific innovation details
(contract-call? .GrowthMint get-innovation u1)
;; Returns: (some {category: u1, name: "...", tokens-minted: u1000000, creator: principal, timestamp: u<block-height>})

;; Get total number of registered innovations
(contract-call? .GrowthMint get-total-innovations)
;; Returns: u<count>

;; Get total tokens minted for a specific category
(contract-call? .GrowthMint get-category-total u1)
;; Returns: u<total>

;; Get all category totals
(contract-call? .GrowthMint get-all-category-totals)
;; Returns: (ok {vertical-farming: u<amount>, lab-grown-meat: u<amount>, cellular-agriculture: u<amount>, food-tech: u<amount>})
```

### User Contributions

```clarity
;; Get user contributions for a specific category
(contract-call? .GrowthMint get-user-category-contribution
    'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM
    u1) ;; Vertical Farming category

;; Get all contributions for a user
(contract-call? .GrowthMint get-user-all-contributions
    'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
;; Returns: (ok {vertical-farming: u<amount>, lab-grown-meat: u<amount>, cellular-agriculture: u<amount>, food-tech: u<amount>, total-balance: u<amount>})
```

### Token Operations

```clarity
;; Transfer tokens
(contract-call? .GrowthMint transfer
    u1000000 ;; 1 GRWT token
    tx-sender
    'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM
    (some 0x01234567)) ;; Optional memo

;; Burn tokens (deflationary mechanism)
(contract-call? .GrowthMint burn u1000000)
;; Returns: (ok true)
```

### Authorization Management

```clarity
;; Add authorized minter (contract owner only)
(contract-call? .GrowthMint set-authorized-minter
    'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM
    true)

;; Check if address is authorized minter
(contract-call? .GrowthMint is-authorized-minter
    'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
;; Returns: true or false
```

## Contract Functions Documentation

### SIP-010 Standard Functions

#### `transfer`
```clarity
(define-public (transfer (amount uint) (sender principal) (recipient principal) (memo (optional (buff 34)))))
```
Transfers tokens from sender to recipient. Caller must be the sender or contract-caller must be sender.

**Parameters:**
- `amount`: Number of tokens to transfer (in micro-units, 6 decimals)
- `sender`: Principal sending the tokens
- `recipient`: Principal receiving the tokens
- `memo`: Optional 34-byte memo

**Returns:** `(ok true)` or error

#### `get-name`
```clarity
(define-read-only (get-name))
```
Returns the token name: "GrowthMint Token"

#### `get-symbol`
```clarity
(define-read-only (get-symbol))
```
Returns the token symbol: "GRWT"

#### `get-decimals`
```clarity
(define-read-only (get-decimals))
```
Returns the number of decimals: u6

#### `get-balance`
```clarity
(define-read-only (get-balance (account principal)))
```
Returns the token balance for a given account.

#### `get-total-supply`
```clarity
(define-read-only (get-total-supply))
```
Returns the total supply of tokens minted.

#### `get-token-uri`
```clarity
(define-read-only (get-token-uri))
```
Returns the contract metadata URI.

### Authorization Functions

#### `set-authorized-minter`
```clarity
(define-public (set-authorized-minter (minter principal) (authorized bool)))
```
Grants or revokes minting authorization. Only callable by contract owner.

**Parameters:**
- `minter`: Principal to authorize or deauthorize
- `authorized`: true to authorize, false to revoke

**Returns:** `(ok true)` or `ERR_UNAUTHORIZED`

#### `is-authorized-minter`
```clarity
(define-read-only (is-authorized-minter (minter principal)))
```
Checks if a principal is authorized to mint tokens.

### Innovation Management Functions

#### `register-innovation`
```clarity
(define-public (register-innovation (category uint) (name (string-utf8 256)) (token-amount uint)))
```
Registers a new food technology innovation and mints tokens to the caller.

**Parameters:**
- `category`: Innovation category (1-4)
- `name`: Innovation name (max 256 characters)
- `token-amount`: Amount of tokens to mint

**Returns:** `(ok innovation-id)` or error

**Errors:**
- `ERR_UNAUTHORIZED`: Caller is not authorized
- `ERR_INVALID_CATEGORY`: Invalid category number
- `ERR_INVALID_AMOUNT`: Token amount is zero

#### `mint-to-recipient`
```clarity
(define-public (mint-to-recipient (recipient principal) (category uint) (name (string-utf8 256)) (token-amount uint)))
```
Registers an innovation and mints tokens to a specified recipient.

**Parameters:**
- `recipient`: Principal to receive minted tokens
- `category`: Innovation category (1-4)
- `name`: Innovation name (max 256 characters)
- `token-amount`: Amount of tokens to mint

**Returns:** `(ok innovation-id)` or error

#### `burn`
```clarity
(define-public (burn (amount uint)))
```
Burns tokens from the caller's balance, reducing total supply.

**Parameters:**
- `amount`: Number of tokens to burn

**Returns:** `(ok true)` or error

### Query Functions

#### `get-innovation`
```clarity
(define-read-only (get-innovation (innovation-id uint)))
```
Retrieves details of a specific innovation.

**Returns:** `(some {...})` with innovation data or `none`

#### `get-total-innovations`
```clarity
(define-read-only (get-total-innovations))
```
Returns the total count of registered innovations.

#### `get-category-total`
```clarity
(define-read-only (get-category-total (category uint)))
```
Returns total tokens minted for a specific category.

#### `get-all-category-totals`
```clarity
(define-read-only (get-all-category-totals))
```
Returns tokens minted for all four categories.

#### `get-user-category-contribution`
```clarity
(define-read-only (get-user-category-contribution (user principal) (category uint)))
```
Returns a user's token contributions for a specific category.

#### `get-user-all-contributions`
```clarity
(define-read-only (get-user-all-contributions (user principal)))
```
Returns a user's contributions across all categories plus total balance.

#### `get-category-name`
```clarity
(define-read-only (get-category-name (category uint)))
```
Returns the human-readable name for a category ID.

### Administrative Functions

#### `set-token-uri`
```clarity
(define-public (set-token-uri (new-uri (optional (string-utf8 256)))))
```
Updates the contract metadata URI. Only callable by contract owner.

## Innovation Categories

The protocol tracks four distinct categories of food innovation:

1. **Vertical Farming (u1)**: Indoor agriculture, hydroponics, aeroponics, controlled environment agriculture
2. **Lab-Grown Meat (u2)**: Cultivated meat, cell-based protein, tissue engineering
3. **Cellular Agriculture (u3)**: Cell-based dairy, egg proteins, biomaterials
4. **Food Tech (u4)**: Food processing innovation, supply chain technology, alternative proteins

## Deployment Guide

### Development Network (Devnet)

1. Start Clarinet console:
```bash
clarinet console
```

2. Deploy contract:
```clarity
(contract-call? .GrowthMint get-name)
```

### Testnet Deployment

1. Configure testnet settings in `settings/Testnet.toml`

2. Deploy using Clarinet:
```bash
clarinet deployments generate --testnet
clarinet deployments apply -p deployments/default.testnet-plan.yaml
```

3. Verify deployment:
```bash
clarinet deployments check --testnet
```

### Mainnet Deployment

1. Update `settings/Mainnet.toml` with production configuration

2. Prepare deployment plan:
```bash
clarinet deployments generate --mainnet
```

3. Review the deployment plan carefully

4. Deploy to mainnet:
```bash
clarinet deployments apply -p deployments/default.mainnet-plan.yaml
```

5. Verify contract on [Stacks Explorer](https://explorer.stacks.co/)

### Post-Deployment Steps

1. **Authorize Minters**: Set up authorized minters for innovation registration
```clarity
(contract-call? .GrowthMint set-authorized-minter '<minter-address> true)
```

2. **Update Token URI**: Set metadata URI if different from default
```clarity
(contract-call? .GrowthMint set-token-uri (some u"https://your-domain.com/metadata"))
```

3. **Document Contract Address**: Record and publish your deployed contract address

4. **Initialize Integration**: Update frontend/backend applications with contract address

## Security Notes

### Access Control

- **Contract Owner**: The deploying address has exclusive administrative privileges
  - Can authorize/deauthorize minters
  - Can update token URI
  - Cannot mint tokens without authorization
  - Cannot transfer user tokens

- **Authorized Minters**: Addresses with minting privileges
  - Can register innovations and mint tokens
  - Cannot modify other users' balances
  - Cannot change authorization settings

### Security Best Practices

1. **Private Key Security**: Store contract owner private keys in hardware wallets or secure key management systems

2. **Minter Authorization**: Only authorize trusted addresses for minting operations. Regularly audit authorized minters.

3. **Amount Validation**: The contract validates all token amounts to prevent zero-value or invalid minting operations

4. **Transfer Authorization**: Transfers require explicit authorization from the token sender

5. **Immutable Records**: Innovation records are permanent and cannot be modified after registration

6. **No Token Seizure**: The contract owner cannot seize or freeze user tokens

### Known Limitations

- **Innovation Immutability**: Once registered, innovation records cannot be edited or deleted
- **No Token Recovery**: Tokens sent to invalid or lost addresses cannot be recovered
- **Category Constraint**: Only four predefined categories are supported
- **Name Length**: Innovation names are limited to 256 UTF-8 characters
- **No Pausability**: Contract does not include pause functionality

### Audit Recommendations

Before mainnet deployment, consider:

1. **Professional Security Audit**: Engage a blockchain security firm for comprehensive review
2. **Formal Verification**: Apply formal verification tools to critical functions
3. **Testnet Testing**: Extensive testing on testnet with real-world scenarios
4. **Bug Bounty Program**: Establish a bug bounty program post-deployment
5. **Multi-Signature**: Consider using multi-sig for contract owner operations

### Error Codes

- `ERR_UNAUTHORIZED (u100)`: Caller lacks required permissions
- `ERR_INVALID_CATEGORY (u101)`: Category ID is not 1-4
- `ERR_ALREADY_EXISTS (u102)`: Resource already exists (reserved)
- `ERR_NOT_FOUND (u103)`: Requested resource not found (reserved)
- `ERR_INVALID_AMOUNT (u104)`: Token amount is zero or invalid
- `ERR_INSUFFICIENT_BALANCE (u105)`: Insufficient token balance (reserved)

## Contributing

Contributions are welcome! Please follow these guidelines:

1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure all tests pass with `clarinet test`
5. Submit a pull request with clear description

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Contact and Support

- Project Website: https://growthmint.io
- Documentation: https://growthmint.io/docs
- GitHub Issues: Use the Issues tab for bug reports and feature requests
- Community: Join discussions in project forums

## Acknowledgments

Built on the Stacks blockchain using Clarity smart contract language. Thanks to the Stacks community for tools, documentation, and support.

---

**Disclaimer**: This smart contract is provided as-is. Users should conduct their own security audits and due diligence before deploying to mainnet or transferring value. The developers are not responsible for any losses incurred through use of this contract.
