# Local Food Security Network

A blockchain-based food security platform that coordinates food pantries, meal programs, and nutrition assistance for food-insecure community members using smart contracts on the Stacks blockchain.

## Overview

The Local Food Security Network provides a transparent, efficient system for managing food distribution, coordinating meal programs, tracking nutrition education, and advocating for food access policies. By leveraging blockchain technology, we ensure accountability in food distribution, transparent resource allocation, and verifiable impact tracking.

## Features

### Food Pantry Management
- **Inventory Tracking**: Real-time monitoring of food supplies and expiration dates
- **Distribution Coordination**: Manage food distribution schedules and beneficiary registration
- **Donor Management**: Track food donations and donor contributions
- **Resource Allocation**: Optimize distribution based on need and availability

### Meal Program Coordination
- **Program Scheduling**: Coordinate meal service times and locations
- **Volunteer Management**: Track volunteer availability and assignments
- **Meal Planning**: Manage nutritionally balanced meal programs
- **Attendance Tracking**: Record meal program participation

### Nutrition Education
- **Educational Programs**: Coordinate nutrition education classes and workshops
- **Resource Distribution**: Share cooking tutorials and healthy recipe guides
- **Skill Building**: Teach meal planning, budgeting, and cooking skills
- **Community Engagement**: Host nutrition-focused community events

### Food Access Advocacy
- **Policy Tracking**: Monitor food security policies and initiatives
- **Campaign Coordination**: Organize advocacy campaigns for food access
- **Impact Documentation**: Track and report food security outcomes
- **Community Voice**: Enable community members to participate in advocacy

## Smart Contract: Food Security Coordinator

The `food-security-coordinator` contract handles all core functionality:

- Food pantry inventory management and distribution scheduling
- Meal program coordination and volunteer assignments
- Nutrition education program tracking and participation
- Donation tracking and donor recognition
- Beneficiary registration and assistance tracking
- Food access advocacy campaign coordination
- Community resource sharing and networking

## Architecture

### Data Structures
- **Pantries**: Inventory levels, distribution schedules, service areas
- **Beneficiaries**: Registration status, assistance received, participation history
- **Donations**: Donor information, donation types, quantities, timestamps
- **Meal Programs**: Schedules, volunteers, attendance, meal types
- **Education Programs**: Class schedules, topics, instructors, participants
- **Advocacy Campaigns**: Goals, progress, community engagement

### Key Functions
- `register-pantry`: Register new food pantry locations
- `record-donation`: Track food and monetary donations
- `register-beneficiary`: Enroll community members for assistance
- `distribute-food`: Record food distribution events
- `schedule-meal-program`: Coordinate meal service programs
- `assign-volunteer`: Manage volunteer assignments
- `track-education`: Record nutrition education participation
- `coordinate-advocacy`: Organize food access advocacy efforts

## Getting Started

### Prerequisites
- Clarinet installed
- Stacks wallet for testing
- Basic understanding of Clarity smart contracts

### Installation

```bash
# Clone the repository
git clone https://github.com/DavidClark316/local-food-security-network.git

# Navigate to project directory
cd local-food-security-network

# Install dependencies
npm install

# Check contracts
clarinet check
```

### Testing

```bash
# Run all tests
npm test

# Run specific test file
npm test tests/food-security-coordinator.test.ts
```

### Deployment

```bash
# Deploy to devnet
clarinet integrate

# Deploy to testnet
clarinet deploy --testnet

# Deploy to mainnet
clarinet deploy --mainnet
```

## Usage Examples

### Registering a Food Pantry
```clarity
(contract-call? .food-security-coordinator register-pantry 
  "Community Food Bank" 
  "123 Main St" 
  u500)
```

### Recording a Donation
```clarity
(contract-call? .food-security-coordinator record-donation 
  u1 
  "canned-goods" 
  u100 
  'ST1DONOR)
```

### Distributing Food
```clarity
(contract-call? .food-security-coordinator distribute-food 
  u1 
  'ST1BENEFICIARY 
  u50)
```

## Benefits

### For Food Pantries
- Transparent inventory management
- Efficient distribution coordination
- Donor recognition and tracking
- Impact reporting and analytics

### For Beneficiaries
- Dignified access to food assistance
- Privacy-preserving registration
- Access to nutrition education
- Participation in advocacy efforts

### For Communities
- Transparent resource allocation
- Coordinated anti-hunger efforts
- Policy advocacy amplification
- Data-driven decision making

## Security

- Beneficiary privacy protected through wallet-based identity
- Donation records are immutable and transparent
- Pantry operations are auditable
- Access controls protect sensitive functions
- Smart contract logic is publicly verifiable

## Roadmap

- **Phase 1**: Core pantry and distribution management (Current)
- **Phase 2**: Enhanced meal program coordination
- **Phase 3**: Nutrition education platform expansion
- **Phase 4**: Policy advocacy and impact tracking tools
- **Phase 5**: Inter-pantry network and resource sharing

## Contributing

Contributions are welcome! Please read our contributing guidelines and submit pull requests for any improvements.

## License

MIT License - see LICENSE file for details

## Contact

- GitHub: [@DavidClark316](https://github.com/DavidClark316)
- Project Link: [https://github.com/DavidClark316/local-food-security-network](https://github.com/DavidClark316/local-food-security-network)

## Acknowledgments

Built with Clarity and Clarinet for the Stacks blockchain ecosystem to combat food insecurity.
