# Scholarly Reputation Protocol

A decentralized blockchain-based system for tracking, validating, and incentivizing academic contributions through tokenized reputation on the Stacks blockchain.

## Overview

The Scholarly Reputation Protocol is a smart contract written in Clarity that enables peer review validation, citation tracking, collaborative research rewards, and community-driven quality assessment with cryptographic stake-based moderation mechanisms. The protocol issues fungible reputation tokens to scholars based on their academic contributions and participation in the ecosystem.

## Features

### Core Capabilities

- Tokenized reputation system using fungible tokens
- Multi-dimensional contribution tracking (reviews, citations, publications, feedback, collaborations)
- Stake-based moderation and review validation
- Community consensus mechanism for review validation
- Comprehensive profile tracking for academic contributors
- Immutable contribution records on the blockchain

### Contribution Types

The protocol rewards five types of academic contributions:

1. **Peer Reviews** - Scholarly review of publications with quality ratings
2. **Citations** - Recognition when work is cited by other scholars
3. **Feedback** - Constructive commentary on academic work
4. **Publications** - Authorship of scholarly works
5. **Collaborations** - Participation in collaborative research projects

## Token System

### Scholarly Reputation Points

The protocol uses a fungible token called `scholarly-reputation-points` that represents academic reputation. Tokens are minted as rewards for contributions and can be staked for moderation privileges.

### Reward Structure

| Contribution Type | Token Reward | Notes |
|------------------|-------------|-------|
| Peer Review | 100 tokens | Requires staking and validation |
| Citation | 50 tokens | Awarded to cited authors |
| Feedback | 25 tokens | For constructive commentary |
| Publication | 200 tokens | Largest reward for original work |
| Collaboration | 75 tokens | For collaborative participation |

## Configuration Constants

### Staking Requirements

- Minimum stake for reviews: 1,000 tokens
- Minimum validators for consensus: 3 validators
- Maximum validators per review: 10 validators

### Review Parameters

- Rating scale: 1-5 (minimum to maximum)
- Minimum review text length: 10 characters
- Maximum review text length: 500 characters

## Core Functions

### Administrative Functions

#### mint-initial-reputation-tokens

Mints initial reputation tokens to bootstrap the ecosystem. Only callable by contract deployer.

**Parameters:**
- `recipient-address` (principal) - Address to receive tokens
- `token-amount` (uint) - Amount of tokens to mint

**Returns:** Token amount minted or error code

### Reward Distribution Functions

#### distribute-peer-review-reward

Awards tokens for completing peer reviews.

**Parameters:**
- `reviewer-address` (principal) - Address of the reviewer
- `reviewed-publication-id` (uint) - ID of the reviewed publication

**Returns:** Reward amount or error code

#### distribute-citation-reward

Awards tokens when a scholar's work is cited.

**Parameters:**
- `cited-author-address` (principal) - Address of the cited author
- `citing-publication-id` (uint) - ID of the citing publication

**Returns:** Reward amount or error code

#### distribute-feedback-reward

Awards tokens for providing feedback.

**Parameters:**
- `feedback-provider-address` (principal) - Address of the feedback provider
- `feedback-reference-id` (uint) - Reference ID for the feedback

**Returns:** Reward amount or error code

#### distribute-publication-reward

Awards tokens for publishing scholarly work.

**Parameters:**
- `author-address` (principal) - Address of the author
- `published-work-id` (uint) - ID of the published work

**Returns:** Reward amount or error code

#### distribute-collaboration-reward

Awards tokens for collaborative participation.

**Parameters:**
- `collaborator-address` (principal) - Address of the collaborator
- `collaborative-project-id` (uint) - ID of the collaborative project

**Returns:** Reward amount or error code

### Staking Functions

#### deposit-stake-for-moderation

Allows scholars to stake tokens for moderation and review validation privileges.

**Parameters:**
- `stake-amount` (uint) - Amount of tokens to stake

**Requirements:**
- Minimum stake: 1,000 tokens
- Sufficient token balance

**Returns:** Staked amount or error code

#### withdraw-staked-tokens

Withdraws previously staked tokens.

**Parameters:**
- `withdrawal-amount` (uint) - Amount to withdraw

**Requirements:**
- Sufficient staked balance

**Returns:** Withdrawn amount or error code

### Review System Functions

#### submit-staked-publication-review

Submits a review for a publication with staked tokens.

**Parameters:**
- `target-publication-id` (uint) - ID of the publication being reviewed
- `assigned-quality-rating` (uint) - Quality rating (1-5)
- `detailed-review-text` (string-ascii 500) - Review commentary
- `committed-stake-amount` (uint) - Amount of tokens to stake

**Requirements:**
- Valid rating (1-5)
- Minimum review text length (10 characters)
- Sufficient staked balance
- Minimum stake amount (1,000 tokens)
- No duplicate reviews

**Returns:** New review identifier or error code

#### validate-submitted-review

Validates a submitted review through community consensus.

**Parameters:**
- `review-identifier` (uint) - ID of the review to validate
- `validation-approval` (bool) - Approval status

**Requirements:**
- Sufficient staked balance (1,000 tokens)
- Review not already validated

**Returns:** Success status or error code

**Note:** When consensus is reached (3+ validators) and approval is given, the reviewer automatically receives their reward.

## Read-Only Functions

### get-scholar-reputation-balance

Returns the token balance of a scholar.

**Parameters:**
- `scholar-address` (principal)

**Returns:** Token balance (uint)

### get-scholar-contribution-profile

Returns the complete contribution profile of a scholar.

**Parameters:**
- `scholar-address` (principal)

**Returns:** Profile object containing:
- `completed-peer-review-count`
- `received-citation-count`
- `provided-feedback-count`
- `published-work-count`
- `collaboration-participation-count`
- `accumulated-reputation-score`

### get-scholar-staked-amount

Returns the amount of tokens currently staked by a scholar.

**Parameters:**
- `scholar-address` (principal)

**Returns:** Staked amount (uint)

### get-publication-review-details

Returns detailed information about a specific review.

**Parameters:**
- `review-identifier` (uint)

**Returns:** Review object or none

### get-review-validation-status

Returns the validation status of a review.

**Parameters:**
- `review-identifier` (uint)

**Returns:** Validation object containing:
- `participating-validators` (list of principals)
- `total-validation-count`
- `reached-consensus`

### get-protocol-statistics

Returns overall protocol statistics.

**Returns:** Statistics object containing:
- `total-contributions` - Total number of contributions
- `total-reviews` - Total number of reviews
- `total-supply` - Total token supply

### calculate-weighted-reputation-score

Calculates the weighted reputation score based on all contribution types.

**Parameters:**
- `scholar-address` (principal)

**Returns:** Weighted score (uint)

### get-total-contribution-count

Returns the total number of contributions by a scholar.

**Parameters:**
- `scholar-address` (principal)

**Returns:** Total contribution count (uint)

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| 100 | ERR-UNAUTHORIZED-ACCESS | Unauthorized access attempt |
| 101 | ERR-INSUFFICIENT-TOKEN-BALANCE | Insufficient token balance |
| 102 | ERR-INVALID-AMOUNT-VALUE | Invalid amount specified |
| 103 | ERR-DUPLICATE-REVIEW-SUBMISSION | Review already submitted |
| 104 | ERR-INSUFFICIENT-STAKE-AMOUNT | Stake amount too low |
| 105 | ERR-REVIEW-RECORD-NOT-FOUND | Review does not exist |
| 106 | ERR-INVALID-RATING-VALUE | Rating outside valid range |
| 107 | ERR-INVALID-RECIPIENT | Invalid recipient address |
| 108 | ERR-INVALID-REVIEW-TEXT | Review text too short |

## Data Structures

### Academic Contributor Profile

Tracks comprehensive contribution metrics for each scholar:

```clarity
{
  completed-peer-review-count: uint,
  received-citation-count: uint,
  provided-feedback-count: uint,
  published-work-count: uint,
  collaboration-participation-count: uint,
  accumulated-reputation-score: uint
}
```

### Publication Review

Stores detailed review information:

```clarity
{
  reviewing-scholar: principal,
  quality-rating: uint,
  staked-token-amount: uint,
  review-commentary: (string-ascii 500),
  submission-block-height: uint,
  community-validated: bool
}
```

### Review Consensus Tracking

Manages validation consensus:

```clarity
{
  participating-validators: (list 10 principal),
  total-validation-count: uint,
  reached-consensus: bool
}
```