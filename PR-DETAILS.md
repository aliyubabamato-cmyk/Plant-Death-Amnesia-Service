## Overview

This PR introduces a blockchain-based therapeutic system for plant enthusiasts struggling with botanical casualties. The service provides two core smart contracts that help users cope with plant care failure through selective memory management and confidence regeneration.

## Changes

### New Smart Contracts

#### 1. `last-watered-timestamp-eraser.clar` (269 lines)

A compassionate data management system that helps users "reset" their plant care history.

**Key Features:**
- Plant registration and tracking system
- Timestamp erasure with historical record keeping
- User statistics tracking (total plants, erasures, guilt-free score)
- Neglect duration calculation
- Erasure recommendation engine

**Public Functions:**
- `register-plant` - Register a new plant with unique ID and name
- `update-watering-timestamp` - Update the last watered timestamp
- `erase-timestamp` - Therapeutically erase watering records with reason
- `deactivate-plant` - Mark a plant as inactive

**Read-Only Functions:**
- `get-plant-record` - Retrieve plant information
- `get-user-statistics` - Get user's plant care statistics
- `get-erasure-history` - View historical erasure records
- `calculate-neglect-duration` - Calculate time since last watering
- `is-erasure-recommended` - Check if erasure is recommended (6+ weeks)

**Data Structures:**
- Plant records with owner, name, timestamps, and active status
- User statistics with total plants, erasures, and guilt-relief scores
- Erasure history with previous timestamps and reasons

#### 2. `this-time-will-be-different-affirmation-bot.clar` (351 lines)

An affirmation generation system providing personalized reassurances about future plant parenting capabilities.

**Key Features:**
- Category-based affirmation generation (watering, sunlight, commitment, general, shopping)
- Dynamic delusion intensity control (1-100 scale)
- Pre-shopping confidence boosters
- Shopping session tracking
- Plant purchase recording
- Cooldown mechanism to prevent spam

**Public Functions:**
- `generate-affirmation` - Generate affirmation by category
- `generate-pre-shopping-affirmation` - Special affirmation before plant shopping
- `record-plant-purchase` - Track actual plants purchased
- `boost-delusion-intensity` - Adjust global delusion level (owner only)

**Read-Only Functions:**
- `get-user-history` - Retrieve user's affirmation history
- `get-affirmation-details` - Get details of specific affirmation
- `get-template-stats` - View template usage statistics
- `get-shopping-session` - Retrieve shopping session data
- `calculate-user-confidence` - Calculate user's confidence score
- `is-ready-for-shopping` - Check if user has sufficient confidence

**Data Structures:**
- User affirmation history with categories, boost scores, and purchase tracking
- Affirmation templates with usage and success rates
- Generated affirmations with timestamps and template references
- Shopping sessions with confidence levels and estimated plants

## Technical Implementation

### Architecture
- **Language:** Clarity smart contracts for Stacks blockchain
- **Development Tool:** Clarinet
- **Contract Independence:** No cross-contract calls or trait dependencies
- **Data Storage:** On-chain maps for persistence

### Key Design Decisions

1. **Timestamp Management:** Uses `stacks-block-height` for reliable temporal tracking
2. **Error Handling:** Comprehensive error constants for clear failure modes
3. **Authorization:** Owner-based access control for plant management
4. **Guilt Relief Algorithm:** Calculates relief score based on neglect duration
5. **Cooldown System:** 10-block cooldown prevents affirmation spam
6. **Confidence Calculation:** Dynamic boost based on category and intensity

### Contract Stats
- **Total Lines:** 620+ lines of Clarity code
- **Public Functions:** 8 total (4 per contract)
- **Read-Only Functions:** 13 total
- **Data Maps:** 7 total
- **Error Types:** 11 comprehensive error codes

## Testing

Contracts have been validated with `clarinet check`:
- ✓ Syntax validation passed
- ✓ Type checking complete
- ⚠️ 7 warnings (unchecked data - standard for user inputs)

## Future Enhancements

- Integration with actual plant care IoT devices
- Machine learning for personalized affirmation generation
- Social features for community support groups
- NFT integration for plant memorial tokens
- Therapist-approved affirmation templates

## Impact

This system provides:
- **Emotional Support:** Reduces guilt associated with plant neglect
- **Behavioral Encouragement:** Confidence boosters for continued plant ownership
- **Data Transparency:** Blockchain-based record keeping
- **Community Building:** Shared experiences for serial plant killers

## Documentation

Comprehensive README included with:
- System architecture overview
- Use case descriptions
- Installation instructions
- Development guidelines
- Disclaimer about actual plant care improvement

---

**Note:** This service is intended for entertainment and emotional support. It will not actually improve plant care skills. Results may vary. Side effects include overconfidence and repeated disappointment.
