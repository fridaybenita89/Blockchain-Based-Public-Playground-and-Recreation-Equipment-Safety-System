# Blockchain-Based Public Playground and Recreation Equipment Safety System

## Overview

This system provides a decentralized solution for managing and tracking public playground safety through five specialized smart contracts. Each contract handles a specific aspect of playground safety compliance, creating an immutable record of inspections, certifications, and maintenance activities.

## System Architecture

### Core Contracts

1. **Equipment Inspection Contract** (`equipment-inspection.clar`)
    - Conducts safety inspections of swings, slides, and climbing equipment
    - Records inspection results and safety ratings
    - Tracks inspector credentials and inspection dates

2. **Installation Certification Contract** (`installation-certification.clar`)
    - Verifies proper installation of playground equipment
    - Ensures compliance with safety standards
    - Issues installation certificates

3. **Surface Maintenance Contract** (`surface-maintenance.clar`)
    - Manages safety surfacing like rubber mats and wood chips
    - Tracks surface condition and maintenance schedules
    - Records surface replacement activities

4. **Age Verification Contract** (`age-verification.clar`)
    - Ensures playground equipment is suitable for intended age groups
    - Validates age-appropriate design and safety features
    - Maintains age group classifications

5. **Accessibility Compliance Contract** (`accessibility-compliance.clar`)
    - Ensures playgrounds meet ADA requirements
    - Tracks accessibility features and compliance status
    - Records accessibility audits and improvements

## Key Features

- **Immutable Records**: All safety data is permanently recorded on the blockchain
- **Transparent Auditing**: Public access to safety inspection history
- **Automated Compliance**: Smart contract validation of safety requirements
- **Decentralized Verification**: Multiple parties can verify safety compliance
- **Real-time Monitoring**: Continuous tracking of equipment safety status

## Data Types

### Equipment Types
- Swings
- Slides
- Climbing structures
- Spring riders
- Merry-go-rounds
- Seesaws

### Age Groups
- Toddler (2-5 years)
- School-age (5-12 years)
- Teen (13+ years)

### Safety Ratings
- u1: Critical failure
- u2: Major issues
- u3: Minor issues
- u4: Good condition
- u5: Excellent condition

## Installation

1. Install Clarinet CLI
2. Clone this repository
3. Run `clarinet check` to validate contracts
4. Run `npm test` to execute test suite
5. Deploy contracts using `clarinet deploy`

## Usage

Each contract can be deployed independently and operates without cross-contract dependencies. The system maintains separate but related records for comprehensive playground safety management.

## Testing

The system includes comprehensive tests using Vitest to validate all contract functionality, error handling, and edge cases.

## Compliance Standards

- CPSC (Consumer Product Safety Commission) guidelines
- ASTM International playground safety standards
- ADA (Americans with Disabilities Act) requirements
- Local municipal safety codes
