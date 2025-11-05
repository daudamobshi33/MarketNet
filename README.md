
A decentralized marketplace smart contract built on Stacks blockchain that enables local verified vendors to sell products and services to their community with transparent reputation management.

## Overview

MarketNet creates a trustworthy community marketplace where:
- **Vendors** can register, get verified, and list products/services
- **Customers** can browse verified vendors, make purchases, and leave reviews
- **Community** benefits from transparent reputation system and local commerce

## Key Features

### 🏪 Vendor Management
- Vendor registration and verification system
- Profile management with contact information
- Reputation tracking based on customer reviews
- Commission and fee management

### 🛒 Product Marketplace
- Product listing with detailed descriptions
- Category organization
- Price management in STX
- Stock tracking and inventory management

### 💰 Transaction System
- Secure payment processing
- Order management and tracking
- Automated commission calculations
- Dispute handling capabilities

### ⭐ Reputation System
- Customer review and rating system
- Vendor reputation scoring
- Review moderation and verification
- Community-driven trust building

## Smart Contract Architecture

### Core Functions

**Vendor Functions:**
- `register-vendor()` - Register as a new vendor
- `update-vendor-profile()` - Update vendor information
- `verify-vendor()` - Admin function to verify vendors
- `add-product()` - List new products
- `update-product()` - Modify product details

**Customer Functions:**
- `purchase-product()` - Buy products from vendors
- `leave-review()` - Rate and review vendors
- `get-vendor-info()` - View vendor profiles
- `get-product-details()` - View product information

**Admin Functions:**
- `set-commission-rate()` - Adjust marketplace fees
- `moderate-review()` - Handle review disputes
- `ban-vendor()` - Remove problematic vendors

### Data Structures

- **Vendors**: Registration info, verification status, reputation scores
- **Products**: Details, pricing, inventory, categories
- **Orders**: Transaction records, delivery status
- **Reviews**: Ratings, comments, timestamps

## Getting Started

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Stacks wallet for testing

### Installation

1. Clone the repository:
   ```bash
   git clone <repository-url>
   cd MarketNet
   ```

2. Check contract syntax:
   ```bash
   clarinet check
   ```

3. Run tests:
   ```bash
   clarinet test
   ```

### Usage

Deploy the contract to your local development environment or testnet to start using the marketplace features.

## Contract Details

- **Language**: Clarity (Stacks blockchain)
- **Network**: Stacks Mainnet/Testnet compatible
- **Token**: STX for all transactions

## Contributing

Contributions are welcome! Please feel free to submit pull requests or open issues for bugs and feature requests.

## License

This project is open source and available under the MIT License.

## Community

Join our community to stay updated on MarketNet development and connect with other users building on the Stacks ecosystem.