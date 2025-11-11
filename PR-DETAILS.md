## Overview

This PR introduces the collectible-registry smart contract, a comprehensive NFT system for tokenizing sports memorabilia with authenticity verification, athlete endorsements, and fractional ownership capabilities.

## Features

### NFT Minting
- **Sports Memorabilia Types**: Jerseys, equipment, cards, photos, and digital collectibles
- **Rich Metadata**: Complete item details including sport, year, event, and descriptions
- **Authenticity Certificates**: Cryptographic hashes verify authenticity
- **Minting Tracking**: Full history of who minted each item

### Athlete Integration
- **Athlete Registry**: Athletes register and verify their identity on-platform
- **Endorsements**: Athletes can sign and endorse collectibles with signature hashes
- **Endorsement Notes**: Custom messages from athletes for each item
- **Statistics Tracking**: Track items endorsed per athlete

### Marketplace
- **Listing System**: Owners list NFTs for sale with custom pricing
- **Direct Purchase**: Buyers can purchase listed items with automatic transfers
- **STX Payments**: Native Stacks token integration for transactions
- **Listing Management**: Activate/deactivate listings as needed

### Fractional Ownership
- **Fractionalization**: High-value items can be split into shares
- **Share Trading**: Users buy fractional shares at defined prices
- **Ownership Tracking**: Track shares per user per collectible
- **Accessibility**: Makes rare items accessible to more collectors

### Provenance
- **Ownership History**: Complete transfer history with timestamps
- **Price Tracking**: Historical prices for all transfers
- **Sequence Numbers**: Ordered provenance records
- **Transparency**: Immutable on-chain records

## Technical Details

### Contract Size
- **550 lines** of Clarity code
- No external dependencies or traits
- Pure on-chain implementation

### Key Functions

**Public Functions:**
- `register-athlete`: Athletes register on the platform
- `mint-collectible`: Create sports memorabilia NFTs
- `endorse-collectible`: Athletes endorse and sign items
- `list-for-sale`: List NFTs in the marketplace
- `buy-collectible`: Purchase listed items
- `transfer-collectible`: Gift or transfer NFTs
- `fractionalize-collectible`: Split items into shares
- `buy-fractional-share`: Purchase fractional ownership

**Read-Only Functions:**
- `get-owner`: Check current NFT owner
- `get-collectible`: Retrieve item metadata
- `get-athlete`: View athlete information
- `get-endorsement`: Check athlete endorsements
- `get-listing`: View marketplace listings
- `get-fractional-info`: Check fractionalization details
- `get-fractional-shares`: View user's share ownership
- `get-provenance`: Access ownership history
- `get-user-stats`: User collection statistics
- `get-token-uri`: Metadata URI for off-chain data

### Data Structures

- **Token Owners**: Maps token IDs to current owners
- **Collectibles**: Complete NFT metadata storage
- **Athletes**: Registered athlete information
- **Endorsements**: Athlete signatures and endorsements
- **Listings**: Active marketplace listings
- **Fractional Shares**: Per-user fractional ownership
- **Fractional Collectibles**: Fractionalization parameters
- **Ownership History**: Complete provenance records
- **User Stats**: Aggregated user statistics

## Use Cases

1. **Game-Worn Jerseys**: Authenticate and trade historic jerseys with athlete endorsements
2. **Championship Items**: Own shares of championship memorabilia
3. **Trading Cards**: Digital trading cards with verified rarity
4. **Signed Equipment**: Balls, bats, gloves with cryptographic athlete signatures
5. **Digital Collectibles**: Exclusive digital content from athletes
6. **Investment**: Fractional ownership of high-value collectibles

## Security Features

- **Ownership Validation**: All transfers require owner authorization
- **Athlete Verification**: Only registered athletes can endorse
- **Payment Security**: STX transfers use native blockchain functionality
- **Double-Endorsement Prevention**: Athletes cannot endorse items multiple times
- **Listing Protection**: Only owners can list their items

## Benefits

### For Collectors
- Verified authenticity eliminates counterfeits
- Fractional ownership provides accessibility
- Complete provenance increases value
- Easy trading and liquidity

### For Athletes
- Direct fan engagement through endorsements
- Combat counterfeit merchandise
- Build authenticated digital legacy
- Potential for secondary market royalties

### For the Market
- Transparent pricing and history
- Reduced authentication friction
- New ownership models
- Trust through immutability

## Testing

Contract passes `clarinet check` with 24 warnings (expected for external input validation).

## Innovation

This contract combines traditional sports memorabilia collecting with blockchain technology, enabling:
- Cryptographic authenticity verification
- Fractional ownership of valuable items
- Athlete-to-fan direct connection
- Complete digital provenance tracking
