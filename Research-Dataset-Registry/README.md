# Genomic Data Marketplace Smart Contract

## Overview

The Genomic Data Marketplace is a decentralized platform built on the Stacks blockchain that facilitates secure and transparent exchange of genomic research datasets between data contributors and research institutions. The platform provides privacy-preserving mechanisms, quality verification, dynamic pricing, reputation management, and automated payment distribution to enable collaborative genomic research while protecting data ownership and participant privacy.

## Key Features

### Dataset Management
- Register genomic datasets with comprehensive metadata
- Set and update dataset pricing
- Toggle dataset availability
- Platform verification system for quality assurance
- Cryptographic hash-based data integrity

### Access Control
- Secure dataset access permissions
- Research purpose tracking
- One-time purchase model per researcher
- Automated payment distribution

### Quality Assurance
- Peer review system with 1-5 star ratings
- Written review submission
- Institutional verification for reviewers
- Performance metrics tracking

### Reputation System
- User profile management
- Reputation scoring
- Institutional verification status
- Earnings and activity tracking

### Platform Governance
- Configurable platform fees (0-25%)
- Marketplace suspension capability
- Administrative controls
- Revenue tracking

## Technical Specifications

### Constants

**Platform Configuration**
- Initial platform fee: 8%
- Maximum platform fee: 25%
- Minimum dataset price: 1,000 microSTX

**Quality Ratings**
- Minimum rating: 1
- Maximum rating: 5

**String Length Limits**
- Metadata URI: 1-512 characters
- Category name: 1-100 characters
- Access tier: 1-30 characters
- Sequencing technology: 1-150 characters
- Research purpose: 1-300 characters
- Review content: 1-1000 characters
- Research focus: 1-100 characters
- Institution name: 1-200 characters

### Data Structures

**Genomic Dataset**
```clarity
{
  dataset-owner: principal,
  cryptographic-data-hash: (buff 32),
  metadata-resource-uri: (string-ascii 512),
  access-price: uint,
  dataset-category: (string-ascii 100),
  access-permission-tier: (string-ascii 30),
  is-currently-available: bool,
  registration-block-height: uint,
  total-purchase-count: uint,
  platform-verified-status: bool,
  genomic-sample-count: uint,
  sequencing-technology-used: (string-ascii 150)
}
```

**User Account Profile**
```clarity
{
  account-reputation-score: uint,
  total-datasets-registered: uint,
  total-datasets-acquired: uint,
  institution-verification-status: bool,
  account-creation-block-height: uint,
  cumulative-earnings-amount: uint,
  primary-research-focus: (string-ascii 100),
  affiliated-institution-name: (string-ascii 200)
}
```

**Dataset Access Permission**
```clarity
{
  permission-granted-block-height: uint,
  is-permission-active: bool,
  payment-transaction-amount: uint,
  access-expiration-block-height: (optional uint),
  stated-research-purpose: (string-ascii 300)
}
```

## Public Functions

### Dataset Operations

**register-genomic-dataset**
```clarity
(register-genomic-dataset 
  (data-hash (buff 32))
  (metadata-uri (string-ascii 512))
  (dataset-price uint)
  (dataset-category (string-ascii 100))
  (access-tier (string-ascii 30))
  (sample-count uint)
  (sequencing-technology (string-ascii 150))
  (research-purpose (string-ascii 300))
)
```
Registers a new genomic dataset in the marketplace. Automatically initializes user profile if needed and assigns a unique dataset identifier.

**modify-dataset-price**
```clarity
(modify-dataset-price (dataset-identifier uint) (updated-price uint))
```
Updates the access price for a dataset. Only the dataset owner can modify pricing.

**modify-dataset-availability**
```clarity
(modify-dataset-availability (dataset-identifier uint))
```
Toggles dataset availability status. Only the dataset owner can modify availability.

### Access Management

**acquire-dataset-access**
```clarity
(acquire-dataset-access 
  (dataset-identifier uint)
  (research-purpose (string-ascii 300))
)
```
Purchases access to a dataset. Automatically distributes payment between the dataset owner and platform administrator. Updates user profiles and performance metrics.

### Quality Review

**submit-dataset-quality-review**
```clarity
(submit-dataset-quality-review
  (dataset-identifier uint)
  (quality-rating uint)
  (review-content (string-utf8 1000))
)
```
Submits a quality review for a dataset. Requires prior dataset access. Updates average rating and review count.

### Administrative Functions

**grant-institution-verification**
```clarity
(grant-institution-verification (user-principal principal))
```
Grants institutional verification status to a user account. Administrator only.

**update-platform-fee-percentage**
```clarity
(update-platform-fee-percentage (updated-fee-percentage uint))
```
Updates the platform fee percentage (0-25%). Administrator only.

**toggle-marketplace-operational-status**
```clarity
(toggle-marketplace-operational-status)
```
Suspends or resumes marketplace operations. Administrator only.

**grant-dataset-platform-verification**
```clarity
(grant-dataset-platform-verification (dataset-identifier uint))
```
Grants platform verification to a dataset. Administrator only.

## Read-Only Functions

**get-dataset-information**
```clarity
(get-dataset-information (dataset-identifier uint))
```
Retrieves complete dataset information.

**get-user-profile**
```clarity
(get-user-profile (user-principal principal))
```
Retrieves user account profile.

**verify-dataset-access-status**
```clarity
(verify-dataset-access-status (dataset-identifier uint) (researcher-principal principal))
```
Checks if a researcher has access to a specific dataset.

**get-access-permission-details**
```clarity
(get-access-permission-details (dataset-identifier uint) (researcher-principal principal))
```
Retrieves detailed access permission information.

**get-quality-review-details**
```clarity
(get-quality-review-details (dataset-identifier uint) (reviewer-principal principal))
```
Retrieves quality review details.

**get-dataset-performance-analytics**
```clarity
(get-dataset-performance-analytics (dataset-identifier uint))
```
Retrieves performance metrics for a dataset.

**get-current-platform-fee-percentage**
```clarity
(get-current-platform-fee-percentage)
```
Returns the current platform fee percentage.

**get-next-dataset-identifier**
```clarity
(get-next-dataset-identifier)
```
Returns the next available dataset identifier.

**get-marketplace-operational-status**
```clarity
(get-marketplace-operational-status)
```
Returns the current marketplace operational status.

**get-contract-administrator**
```clarity
(get-contract-administrator)
```
Returns the contract administrator principal.

**get-comprehensive-platform-statistics**
```clarity
(get-comprehensive-platform-statistics)
```
Retrieves comprehensive platform statistics including total transactions, revenue, and operational status.

## Error Codes

- ERR-UNAUTHORIZED-ACCESS (200): Caller lacks required permissions
- ERR-RESOURCE-NOT-FOUND (201): Requested resource does not exist
- ERR-OPERATION-FORBIDDEN (202): Operation not allowed for caller
- ERR-INSUFFICIENT-PAYMENT-AMOUNT (203): Payment amount insufficient
- ERR-DUPLICATE-IDENTIFIER (204): Identifier already exists
- ERR-INVALID-PRICE-VALUE (205): Price below minimum threshold
- ERR-DATASET-UNAVAILABLE (206): Dataset not currently available
- ERR-ACCESS-ALREADY-GRANTED (207): Access already granted to researcher
- ERR-INVALID-INPUT-PARAMETER (208): Invalid parameter value
- ERR-MARKETPLACE-SUSPENDED (209): Marketplace operations suspended
- ERR-INVALID-RATING-VALUE (210): Rating outside valid range
- ERR-NO-DATASET-ACCESS (211): Researcher lacks dataset access
- ERR-INVALID-IDENTIFIER-VALUE (212): Invalid identifier value
- ERR-TEXT-LENGTH-VIOLATION (213): Text length outside valid range
- ERR-INVALID-HASH-FORMAT (214): Cryptographic hash format invalid
- ERR-INVALID-PRINCIPAL-ADDRESS (215): Invalid principal address

## Payment Distribution

When a researcher purchases dataset access:
1. Platform fee is calculated based on current fee percentage
2. Platform fee is transferred to contract administrator
3. Remaining amount is transferred to dataset owner
4. User profiles and metrics are updated automatically

## Security Considerations

- Dataset owners cannot purchase their own datasets
- Access permissions are one-time purchases
- Only dataset owners can modify their dataset properties
- Administrative functions restricted to contract administrator
- All user inputs validated for length and format
- Cryptographic hashes verified for proper length