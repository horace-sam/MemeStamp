# MemeStamp

A decentralized protocol for minting internet meme creation timestamps and viral content ownership claims on the Stacks blockchain. MemeStamp enables creators to establish verifiable proof of meme creation, claim ownership, and track viral engagement through on-chain endorsements.

## Overview

MemeStamp provides a transparent, immutable system for registering meme content with cryptographic proof of creation time. Content creators can mint unique timestamps for their memes, preventing duplication and establishing clear ownership rights. The protocol includes a viral scoring mechanism powered by community endorsements.

## Features

- **Immutable Timestamp Registration**: Mint memes with blockchain-verified creation timestamps
- **Content Hash Verification**: Prevent duplicate meme registration using cryptographic content hashes
- **Ownership Proof**: Establish and verify creator ownership on-chain
- **Viral Score Tracking**: Community-driven endorsement system to measure meme popularity
- **Duplicate Prevention**: Built-in registry to ensure content uniqueness
- **User Portfolio**: Track total meme count per creator
- **Endorsement Management**: Add or remove endorsements with automatic viral score updates

## Technical Specifications

- **Blockchain**: Stacks
- **Smart Contract Language**: Clarity (Version 3)
- **Network Support**: Mainnet, Testnet, Devnet
- **Contract Name**: MemeStamp
- **Version**: 1.0.0

### Data Structures

#### Meme Record
```clarity
{
    creator: principal,
    content-hash: (string-ascii 64),
    title: (string-utf8 100),
    timestamp: uint,
    viral-score: uint
}
```

#### Storage Maps
- **memes**: Primary storage for meme metadata indexed by meme-id
- **content-registry**: Content hash to meme-id mapping for duplicate prevention
- **user-memes**: User to meme count mapping for portfolio tracking
- **viral-endorsements**: Meme endorsement records indexed by meme-id and endorser

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) (v1.0.0 or higher)
- [Node.js](https://nodejs.org/) (v16 or higher)
- Stacks wallet for deployment

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd MemeStamp
```

2. Navigate to the contract directory:
```bash
cd MemeStamp_contract
```

3. Install dependencies:
```bash
npm install
```

4. Verify contract setup:
```bash
clarinet check
```

5. Run tests (if available):
```bash
clarinet test
```

## Usage Examples

### Minting a Meme

Register a new meme with a content hash and title:

```clarity
(contract-call? .MemeStamp mint-meme
    "a1b2c3d4e5f6..."
    u"Distracted Boyfriend Meme")
```

**Parameters:**
- `content-hash`: SHA-256 hash of the meme content (64-character ASCII string)
- `title`: Meme title (up to 100 UTF-8 characters)

**Returns:** `(ok uint)` - The newly created meme ID

### Endorsing a Meme

Increase a meme's viral score by endorsing it:

```clarity
(contract-call? .MemeStamp endorse-meme u1)
```

**Parameters:**
- `meme-id`: The ID of the meme to endorse

**Returns:** `(ok true)` on success

### Removing an Endorsement

Remove your endorsement from a meme:

```clarity
(contract-call? .MemeStamp remove-endorsement u1)
```

**Parameters:**
- `meme-id`: The ID of the meme to remove endorsement from

**Returns:** `(ok true)` on success

### Querying Meme Details

Retrieve complete meme information:

```clarity
(contract-call? .MemeStamp get-meme u1)
```

**Returns:** Optional meme record with creator, content-hash, title, timestamp, and viral-score

### Verifying Ownership

Check if a user owns a specific meme:

```clarity
(contract-call? .MemeStamp verify-ownership u1 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

**Returns:** `(ok bool)` - true if the user is the creator

### Checking Endorsement Status

Determine if a user has endorsed a meme:

```clarity
(contract-call? .MemeStamp has-endorsed u1 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

**Returns:** `bool` - true if the user has endorsed the meme

### Getting Viral Score

Retrieve a meme's current viral score:

```clarity
(contract-call? .MemeStamp get-viral-score u1)
```

**Returns:** `(ok uint)` - The meme's viral score

### Querying by Content Hash

Find a meme using its content hash:

```clarity
(contract-call? .MemeStamp get-meme-by-hash "a1b2c3d4e5f6...")
```

**Returns:** Optional record containing the meme-id

### Getting Total Meme Count

Retrieve the total number of memes minted:

```clarity
(contract-call? .MemeStamp get-total-memes)
```

**Returns:** `(ok uint)` - Total meme count

### Getting User's Meme Count

Check how many memes a user has created:

```clarity
(contract-call? .MemeStamp get-user-meme-count 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

**Returns:** `uint` - Number of memes created by the user

## Contract Functions Documentation

### Public Functions

#### mint-meme
```clarity
(define-public (mint-meme (content-hash (string-ascii 64)) (title (string-utf8 100)))
```
Creates a new meme timestamp claim with the provided content hash and title. Validates input, checks for duplicates, registers the meme, and updates user statistics.

**Error Codes:**
- `u104`: Invalid input (empty content-hash or title)
- `u102`: Content already exists

#### endorse-meme
```clarity
(define-public (endorse-meme (meme-id uint))
```
Adds an endorsement to a meme, incrementing its viral score. Each user can only endorse a meme once.

**Error Codes:**
- `u101`: Meme not found
- `u102`: User already endorsed this meme

#### remove-endorsement
```clarity
(define-public (remove-endorsement (meme-id uint))
```
Removes a user's endorsement from a meme, decrementing its viral score. Only the endorser can remove their own endorsement.

**Error Codes:**
- `u101`: Meme not found or endorsement not found

### Read-Only Functions

#### get-meme
```clarity
(define-read-only (get-meme (meme-id uint))
```
Retrieves complete meme details by ID.

#### get-meme-by-hash
```clarity
(define-read-only (get-meme-by-hash (content-hash (string-ascii 64)))
```
Looks up a meme ID using its content hash.

#### has-endorsed
```clarity
(define-read-only (has-endorsed (meme-id uint) (user principal))
```
Checks if a specific user has endorsed a meme.

#### get-total-memes
```clarity
(define-read-only (get-total-memes)
```
Returns the total number of memes registered in the protocol.

#### get-user-meme-count
```clarity
(define-read-only (get-user-meme-count (user principal))
```
Returns the number of memes created by a specific user.

#### verify-ownership
```clarity
(define-read-only (verify-ownership (meme-id uint) (user principal))
```
Verifies if a user is the creator of a specific meme.

#### get-viral-score
```clarity
(define-read-only (get-viral-score (meme-id uint))
```
Retrieves the current viral score (endorsement count) for a meme.

## Deployment Guide

### Local Development (Devnet)

1. Start the local development environment:
```bash
clarinet integrate
```

2. Deploy the contract:
```bash
clarinet deploy --devnet
```

### Testnet Deployment

1. Configure your testnet settings in `settings/Testnet.toml`:
```toml
[network]
name = "testnet"
```

2. Deploy to testnet:
```bash
clarinet deploy --testnet
```

3. Note the deployed contract address for integration.

### Mainnet Deployment

1. Configure mainnet settings in `settings/Mainnet.toml`

2. Ensure you have sufficient STX for deployment fees

3. Deploy to mainnet:
```bash
clarinet deploy --mainnet
```

4. Verify the deployment:
```bash
clarinet console
```

### Post-Deployment

After deployment, verify the contract:

1. Check contract deployment status on [Stacks Explorer](https://explorer.stacks.co/)
2. Test basic functions (mint, endorse, query)
3. Monitor contract activity and gas costs
4. Document the deployed contract address for client integration

## Security Notes

### Content Hash Generation

- **Always use SHA-256**: Generate content hashes using SHA-256 for consistency
- **Include metadata**: Hash should include the complete meme content to ensure uniqueness
- **Off-chain storage**: Store actual meme content off-chain (IPFS, Arweave, etc.)
- **Verify hashes**: Validate content hash format (64 ASCII characters) before minting

### Access Control

- **No transfer mechanism**: Memes cannot be transferred between users (ownership is permanent)
- **Immutable records**: Once minted, meme metadata cannot be modified
- **Endorsement limits**: Each user can only endorse a meme once

### Best Practices

1. **Duplicate Prevention**: Always check if content exists before minting
2. **Input Validation**: Validate title and content-hash length before submission
3. **Gas Optimization**: Batch read-only queries when possible
4. **Error Handling**: Implement proper error handling for all error codes
5. **Off-chain Verification**: Verify content authenticity off-chain before minting

### Known Limitations

- **No metadata updates**: Meme information cannot be modified after creation
- **No deletion**: Memes cannot be deleted from the registry
- **Score manipulation**: Viral scores rely on honest endorsements
- **Storage costs**: Each meme consumes blockchain storage

### Audit Recommendations

- Review the contract logic for potential edge cases
- Test endorsement mechanism for race conditions
- Verify integer overflow protection in viral score calculations
- Assess gas costs for high-frequency operations
- Consider implementing rate limiting for spam prevention

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | err-owner-only | Operation restricted to contract owner |
| u101 | err-not-found | Requested resource not found |
| u102 | err-already-exists | Resource already exists (duplicate) |
| u103 | err-unauthorized | User not authorized for operation |
| u104 | err-invalid-input | Invalid input parameters |

## Contributing

Contributions are welcome! Please follow these guidelines:

1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure all tests pass with `clarinet test`
5. Submit a pull request with detailed description

## License

This project is open source. Please review the LICENSE file for details.

## Support

For issues, questions, or contributions:
- Open an issue on the repository
- Review existing documentation
- Check the Stacks blockchain documentation

## Resources

- [Stacks Blockchain](https://www.stacks.co/)
- [Clarity Language](https://docs.stacks.co/clarity/)
- [Clarinet Documentation](https://docs.hiro.so/clarinet/)
- [Stacks Explorer](https://explorer.stacks.co/)
