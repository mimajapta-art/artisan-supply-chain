A blockchain-based verification platform for authenticating raw material origins in artisan goods production, including jewelry, leather goods, and textiles.

## Overview

This smart contract provides transparent, immutable tracking of raw materials from their origin through the supply chain to finished artisan products. It enables consumers, artisans, and regulatory bodies to verify the authenticity and ethical sourcing of materials used in high-value goods.

## Core Features

### Material Registration
- Register raw materials with unique identifiers
- Record origin location, harvest/extraction date, and material type
- Attach certifications and quality grades
- Link to verified suppliers

### Supplier Management
- Register verified suppliers with comprehensive profiles
- Track supplier reputation and verification status
- Maintain supplier location and specialization data
- Record certification and compliance information

### Batch Tracking
- Create material batches with detailed provenance
- Track batch movements through processing stages
- Record quantity and quality metrics
- Link batches to final products

### Product Authentication
- Register finished artisan products
- Link products to source material batches
- Provide tamper-proof verification codes
- Enable end-consumer authentication

### Chain of Custody
- Record every transfer of ownership
- Track processing and transformation steps
- Maintain timestamps for all transactions
- Create audit trails for compliance

## Material Types Supported

- **Precious Metals**: Gold, silver, platinum
- **Gemstones**: Diamonds, emeralds, rubies, sapphires
- **Leather**: Cowhide, exotic leathers, vegetable-tanned leather
- **Textiles**: Organic cotton, silk, wool, linen
- **Wood**: Sustainably harvested hardwoods

## Use Cases

1. **Conflict-Free Gemstone Verification**: Verify diamonds and gemstones come from ethical sources
2. **Leather Goods Traceability**: Track leather from tannery to finished product
3. **Textile Origin Authentication**: Confirm organic cotton or silk origins
4. **Precious Metal Sourcing**: Verify gold and silver come from responsible mines
5. **Fair Trade Compliance**: Demonstrate fair labor practices throughout supply chain

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Stacks blockchain wallet

### Installation

```bash
cd artisan-supply-chain
clarinet check
```

### Running Tests

```bash
clarinet test
```

## Contract Functions

### Registration Functions
- `register-supplier`: Add verified supplier to the network
- `register-material`: Record new raw material entry
- `create-batch`: Group materials into tracked batches
- `register-product`: Register finished artisan product

### Transfer Functions
- `transfer-material`: Move material between parties
- `transfer-batch`: Transfer batch ownership
- `process-batch`: Record processing/transformation

### Verification Functions
- `verify-material-origin`: Confirm material source
- `verify-product-chain`: Validate complete supply chain
- `check-certifications`: Review compliance certificates

### Query Functions
- `get-material-details`: Retrieve material information
- `get-batch-history`: View complete batch journey
- `get-product-provenance`: Access full product lineage

## Data Integrity

All records are immutable once written to the blockchain. This ensures:
- No retroactive alterations of origin data
- Permanent audit trails
- Cryptographic proof of authenticity
- Transparent compliance verification

## Benefits

- **For Artisans**: Demonstrate ethical sourcing and justify premium pricing
- **For Consumers**: Verify authenticity and ethical production claims
- **For Regulators**: Efficient compliance monitoring and enforcement
- **For Suppliers**: Build reputation through verified track records

## Security Considerations

- Only authorized parties can register new entries
- Material ownership transfers require explicit authorization
- Verification codes are cryptographically generated
- All sensitive data is recorded on-chain for transparency

## License

MIT License
