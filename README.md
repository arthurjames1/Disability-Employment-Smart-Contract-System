# Disability Employment and Workplace Accommodation Smart Contract System

A comprehensive Clarity smart contract system designed to manage disability employment programs, workplace accommodations, and advocacy initiatives on the Stacks blockchain.

## Overview

This system provides a decentralized platform for managing:

- **Reasonable Accommodation Requests**: Track and manage workplace accommodation requests and their implementation status
- **Job Placement Programs**: Monitor success rates, employer participation, and employment outcomes
- **Wage Transparency**: Provide transparent reporting of employment compensation and benefits
- **Skills Development**: Coordinate vocational training and skill-building programs
- **Advocacy Programs**: Support disability advocacy initiatives and workplace inclusion efforts

## Smart Contracts

### 1. Employment Core Contract (`employment-core.clar`)
- Manages job postings, applications, and placement tracking
- Handles employment status updates and outcome reporting
- Provides wage transparency and compensation data

### 2. Accommodation Request Contract (`accommodation-request.clar`)
- Processes reasonable accommodation requests
- Tracks implementation status and effectiveness
- Manages accommodation approval workflows

### 3. Employer Participation Contract (`employer-participation.clar`)
- Registers participating employers and their commitment levels
- Tracks employer compliance with accessibility standards
- Manages employer incentive programs

### 4. Training and Skills Contract (`training-skills.clar`)
- Coordinates vocational training programs
- Tracks skill development progress and certifications
- Manages training provider partnerships

### 5. Advocacy and Reporting Contract (`advocacy-reporting.clar`)
- Supports advocacy initiatives and campaigns
- Generates comprehensive system reports
- Manages transparency and accountability metrics

## Key Features

- **Decentralized Governance**: Community-driven decision making for program policies
- **Transparency**: All employment outcomes and accommodation data publicly verifiable
- **Privacy Protection**: Personal information encrypted while maintaining system transparency
- **Incentive Alignment**: Token-based rewards for successful placements and accommodations
- **Compliance Tracking**: Automated monitoring of accessibility and employment law compliance

## Data Types

- **Employment Records**: Job details, application status, placement outcomes
- **Accommodation Requests**: Type, status, implementation timeline, effectiveness
- **Employer Profiles**: Participation level, compliance status, success metrics
- **Training Programs**: Course details, completion rates, certification tracking
- **Advocacy Metrics**: Campaign progress, impact measurements, community engagement

## Getting Started

1. Install Clarinet CLI
2. Clone this repository
3. Run `clarinet check` to validate contracts
4. Run `clarinet test` to execute test suite
5. Deploy to testnet with `clarinet deploy`

## Testing

The system includes comprehensive tests using Vitest to ensure:
- Contract function correctness
- Data integrity and validation
- Access control and permissions
- Integration between contracts
- Edge case handling

## Contributing

This project aims to improve employment opportunities and workplace accessibility for people with disabilities. Contributions are welcome from developers, disability advocates, and employment specialists.

## License

MIT License - Built for the disability community with transparency and accessibility in mind.
