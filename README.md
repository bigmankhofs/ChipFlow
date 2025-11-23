# ChipFlow

A blockchain-based traceability protocol that tokenizes electronic component data, providing on-chain proof of authenticity and origin to combat counterfeit threats in the electronics supply chain.

## Overview

ChipFlow leverages the Stacks blockchain to create immutable records of electronic components throughout their lifecycle. By minting components as non-fungible tokens (NFTs), the protocol enables manufacturers, distributors, and end-users to verify authenticity and track the complete chain of custody for electronic components.

## Features

- **Component Tokenization**: Each electronic component is represented as a unique NFT with embedded metadata
- **Manufacturer Authorization**: Only authorized manufacturers can mint component tokens, ensuring trust in the supply chain
- **Complete Metadata Storage**: Records component type, serial number, manufacture date, origin country, and batch number
- **Chain of Custody Tracking**: Maintains an immutable history of all transfers with timestamps and notes
- **Verification System**: Allows authorized parties to verify or flag components as potentially counterfeit
- **Transparency**: All component data and transfer history is publicly readable on-chain
- **Counterfeit Prevention**: Creates an unforgeable digital twin for each physical component

## Technical Specifications

- **Blockchain**: Stacks (Layer 2 on Bitcoin)
- **Smart Contract Language**: Clarity
- **Clarity Version**: 3
- **Token Standard**: Non-Fungible Token (NFT)
- **Contract Name**: ChipFlow

### Data Structures

#### Component Metadata
Each component token stores:
- Manufacturer principal address
- Component type (up to 50 characters)
- Serial number (up to 100 characters)
- Manufacture date (block height)
- Origin country (up to 50 characters)
- Batch number (up to 50 characters)
- Verification status (boolean)

#### Custody Chain Records
Each transfer records:
- Previous owner principal
- New owner principal
- Transfer date (block height)
- Transfer notes (up to 200 characters)

## Installation

### Prerequisites

- Node.js (v16 or higher)
- Clarinet CLI (latest version)
- Stacks wallet for deployment

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd ChipFlow
```

2. Install dependencies:
```bash
cd ChipFlow_contract
npm install
```

3. Verify installation:
```bash
clarinet --version
```

## Usage Examples

### Initialize the Contract

After deployment, initialize the contract to add the contract owner as an authorized manufacturer:

```clarity
(contract-call? .ChipFlow initialize)
```

### Add Authorized Manufacturer

Only the contract owner can authorize manufacturers:

```clarity
(contract-call? .ChipFlow add-manufacturer 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

### Mint a Component

Authorized manufacturers can mint new component tokens:

```clarity
(contract-call? .ChipFlow mint-component
  'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7  ;; recipient
  "Microcontroller"                              ;; component-type
  "MC-2024-001234"                               ;; serial-number
  u140000                                         ;; manufacture-date
  "Taiwan"                                        ;; origin-country
  "BATCH-2024-A1"                                ;; batch-number
)
```

### Transfer Component with Custody Tracking

Transfer a component and record the transaction in the custody chain:

```clarity
(contract-call? .ChipFlow transfer-component
  u1                                              ;; token-id
  tx-sender                                       ;; sender
  'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7    ;; recipient
  "Transferred to authorized distributor"        ;; notes
)
```

### Query Component Data

Retrieve complete component information:

```clarity
(contract-call? .ChipFlow get-component-data u1)
```

### View Custody History

Access specific transfer records:

```clarity
(contract-call? .ChipFlow get-custody-record u1 u0)  ;; token-id, transfer-index
(contract-call? .ChipFlow get-transfer-count u1)     ;; total transfers
```

### Verify or Flag Components

Manufacturers or contract owner can verify authenticity:

```clarity
(contract-call? .ChipFlow verify-component u1)
```

Or flag suspicious components:

```clarity
(contract-call? .ChipFlow flag-component u1)
```

## Contract Functions Documentation

### Public Functions

#### `initialize`
Initializes the contract by adding the contract owner as an authorized manufacturer.
- **Access**: Contract owner only
- **Returns**: `(ok bool)`

#### `add-manufacturer (manufacturer principal)`
Authorizes a new manufacturer to mint component tokens.
- **Parameters**:
  - `manufacturer`: Principal address to authorize
- **Access**: Contract owner only
- **Returns**: `(ok bool)`

#### `remove-manufacturer (manufacturer principal)`
Revokes manufacturer authorization.
- **Parameters**:
  - `manufacturer`: Principal address to revoke
- **Access**: Contract owner only
- **Returns**: `(ok bool)`

#### `mint-component`
Mints a new component NFT with associated metadata.
- **Parameters**:
  - `recipient`: Principal address to receive the token
  - `component-type`: Type of component (string-ascii 50)
  - `serial-number`: Unique serial number (string-ascii 100)
  - `manufacture-date`: Manufacturing date (uint, block height)
  - `origin-country`: Country of origin (string-ascii 50)
  - `batch-number`: Manufacturing batch (string-ascii 50)
- **Access**: Authorized manufacturers only
- **Returns**: `(ok uint)` - The new token ID

#### `transfer-component`
Transfers a component token and records the custody change.
- **Parameters**:
  - `token-id`: ID of the component token
  - `sender`: Current owner principal
  - `recipient`: New owner principal
  - `notes`: Transfer notes (string-ascii 200)
- **Access**: Token owner only
- **Returns**: `(ok bool)`

#### `verify-component (token-id uint)`
Marks a component as verified/authentic.
- **Parameters**:
  - `token-id`: ID of the component token
- **Access**: Manufacturer or contract owner
- **Returns**: `(ok bool)`

#### `flag-component (token-id uint)`
Flags a component as potentially counterfeit.
- **Parameters**:
  - `token-id`: ID of the component token
- **Access**: Manufacturer or contract owner
- **Returns**: `(ok bool)`

#### `transfer (token-id uint) (sender principal) (recipient principal)`
Simple transfer function without custody tracking (use `transfer-component` for full tracking).
- **Parameters**:
  - `token-id`: ID of the component token
  - `sender`: Current owner principal
  - `recipient`: New owner principal
- **Access**: Token owner only
- **Returns**: `(ok bool)`

### Read-Only Functions

#### `get-component-data (token-id uint)`
Returns complete component metadata.
- **Returns**: `(optional component-data)`

#### `get-custody-record (token-id uint) (transfer-index uint)`
Returns a specific custody chain entry.
- **Returns**: `(optional custody-record)`

#### `get-transfer-count (token-id uint)`
Returns total number of transfers for a component.
- **Returns**: `uint`

#### `is-authorized-manufacturer (manufacturer principal)`
Checks if an address is an authorized manufacturer.
- **Returns**: `bool`

#### `get-last-token-id`
Returns the most recently minted token ID.
- **Returns**: `(ok uint)`

#### `get-owner (token-id uint)`
Returns the current owner of a component token.
- **Returns**: `(ok (optional principal))`

#### `get-token-uri (token-id uint)`
Returns token URI for metadata (currently returns none).
- **Returns**: `(ok (optional string))`

### Error Codes

- `u100` - err-owner-only: Action restricted to contract owner
- `u101` - err-not-token-owner: Caller is not the token owner
- `u102` - err-token-exists: Token already exists
- `u103` - err-token-not-found: Token does not exist
- `u104` - err-not-authorized: Caller is not authorized
- `u105` - err-invalid-manufacturer: Manufacturer is not authorized

## Deployment Guide

### Local Development (Devnet)

1. Start the Clarinet console:
```bash
cd ChipFlow_contract
clarinet console
```

2. Deploy and test in the REPL:
```clarity
(contract-call? .ChipFlow initialize)
```

### Testnet Deployment

1. Configure your testnet settings in `settings/Testnet.toml`

2. Check contract deployment plan:
```bash
clarinet deployments generate --testnet
```

3. Deploy to testnet:
```bash
clarinet deployments apply --testnet
```

### Mainnet Deployment

1. Configure your mainnet settings in `settings/Mainnet.toml`

2. Ensure thorough testing on testnet before proceeding

3. Generate deployment plan:
```bash
clarinet deployments generate --mainnet
```

4. Review the deployment plan carefully

5. Deploy to mainnet:
```bash
clarinet deployments apply --mainnet
```

6. After deployment, immediately call `initialize` to set up the contract owner as an authorized manufacturer

## Testing

Run the test suite:

```bash
npm test
```

Run tests with coverage and cost analysis:

```bash
npm run test:report
```

Watch mode for continuous testing:

```bash
npm run test:watch
```

## Security Considerations

### Access Control
- **Manufacturer Authorization**: Only the contract owner can add or remove authorized manufacturers. This creates a centralized trust point that should be managed carefully.
- **Minting Restrictions**: Only authorized manufacturers can mint new component tokens, preventing unauthorized token creation.
- **Verification Rights**: Only the original manufacturer or contract owner can verify or flag components.

### Best Practices
1. **Contract Owner Security**: The contract owner address should be secured with multi-signature or hardware wallet protection.
2. **Manufacturer Vetting**: Thoroughly vet manufacturers before authorization, as they can create permanent on-chain records.
3. **Regular Audits**: Periodically review the list of authorized manufacturers and revoke access when necessary.
4. **Transfer Verification**: Always use `transfer-component` instead of the simple `transfer` function to maintain complete custody chains.
5. **Data Validation**: Verify all component data off-chain before minting to ensure accuracy of on-chain records.

### Known Limitations
- Once a component is minted, its core metadata (serial number, manufacture date, etc.) cannot be modified.
- The verification flag can be toggled, but historical verification states are not tracked.
- Token URI functionality is not implemented in the current version.
- There is no batch minting capability; components must be minted individually.

### Audit Status
This contract has not undergone a professional security audit. Use in production environments at your own risk.

## Use Cases

1. **Supply Chain Verification**: Distributors and retailers can verify the authenticity of components before accepting shipments.
2. **Quality Assurance**: Manufacturers can track components through the supply chain and identify issues with specific batches.
3. **Warranty Management**: Link warranty information to component tokens for automated warranty verification.
4. **Recall Management**: Quickly identify and locate affected components based on batch numbers.
5. **Compliance Reporting**: Generate immutable records for regulatory compliance and auditing purposes.
6. **Counterfeit Detection**: End-users can verify component authenticity before installation in critical systems.

## Contributing

Contributions are welcome! Please ensure that:
- All tests pass before submitting pull requests
- New features include appropriate test coverage
- Code follows Clarity best practices and style guidelines
- Documentation is updated to reflect changes

## License

This project is open source. Please review the license file for terms and conditions.

## Support

For questions, issues, or feature requests, please open an issue in the project repository.

## Acknowledgments

Built on the Stacks blockchain, leveraging Bitcoin's security for supply chain integrity.
