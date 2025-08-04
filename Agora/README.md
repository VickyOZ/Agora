# Agora 🏛️

**Decentralized Social Governance Platform on Stacks**

Agora is a Bitcoin-secured platform that combines social networking with decentralized governance, enabling communities to make collective decisions through reputation-weighted voting while fostering meaningful social interactions.

## 🌟 Features

### Governance
- **Proposal Creation**: Community members can create governance proposals for voting
- **Reputation-Weighted Voting**: Voting power is determined by community reputation
- **Multiple Proposal Types**: Support for governance, social, and funding proposals
- **Transparent Decision Making**: All votes and proposals are recorded on the Bitcoin blockchain

### Social Features
- **User Profiles**: Create and customize your community profile
- **Social Posts**: Share thoughts, updates, and proposal discussions
- **Engagement System**: Like posts and build community connections
- **Reputation System**: Earn reputation through participation and quality contributions

### Security
- **Bitcoin-Secured**: All data is secured by Bitcoin's proof-of-work consensus
- **Decentralized**: No central authority controls the platform
- **Transparent**: All interactions are publicly verifiable on-chain

## 🏗️ Architecture

Agora is built on the Stacks blockchain using Clarity smart contracts, providing:

- **Smart Contract Logic**: Core governance and social features implemented in Clarity
- **Bitcoin Settlement**: Final settlement and security provided by Bitcoin
- **Web3 Frontend**: Modern web interface for seamless user experience

## 🚀 Getting Started

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Stacks development environment
- [Node.js](https://nodejs.org/) (v16 or higher)
- [Stacks Wallet](https://wallet.hiro.so/) - For interacting with the dApp

### Installation

1. Clone the repository:
```bash
git clone https://github.com/VickyOZ/agora.git
cd agora
```

2. Install dependencies:
```bash
npm install
```

3. Initialize Clarinet project:
```bash
clarinet integrate
```

4. Run tests:
```bash
clarinet test
```

5. Deploy locally:
```bash
clarinet console
```

## 📝 Smart Contract Functions

### User Management
- `create-profile(username, bio)` - Create a user profile
- `get-profile(user)` - Retrieve user profile information
- `get-reputation(user)` - Check user's reputation score

### Governance
- `create-proposal(title, description, type)` - Create a new proposal
- `vote-on-proposal(proposal-id, vote)` - Vote on a proposal
- `get-proposal(proposal-id)` - Retrieve proposal details

### Social Features
- `create-post(content, proposal-id?)` - Create a social post
- `like-post(post-id)` - Like a post
- `get-post(post-id)` - Retrieve post details

## 🎯 Usage Examples

### Creating a Profile
```clarity
(contract-call? .agora create-profile "alice" "Community member passionate about decentralized governance")
```

### Creating a Proposal
```clarity
(contract-call? .agora create-proposal 
  "Increase Voting Period" 
  "Proposal to extend voting period from 1 week to 2 weeks for better participation"
  "governance")
```

### Voting on a Proposal
```clarity
(contract-call? .agora vote-on-proposal u1 true)
```

## 🤝 Contributing

We welcome contributions from the community! 

### Development Guidelines

- Write comprehensive tests for new features
- Follow Clarity best practices and security guidelines
- Update documentation for any new functionality
- Ensure all tests pass before submitting PR

## 🛣️ Roadmap

- [ ] **Phase 1**: Core governance and social features ✅
- [ ] **Phase 2**: Advanced reputation algorithms
- [ ] **Phase 3**: Integration with other Stacks DeFi protocols
- [ ] **Phase 4**: Cross-chain governance capabilities
- [ ] **Phase 5**: Advanced social features (groups, messaging)

## 📊 Reputation System

Users earn reputation through various activities:

- **Creating Profile**: +10 reputation
- **Creating Posts**: +2 reputation per post
- **Receiving Likes**: +1 reputation per like
- **Voting on Proposals**: +1 reputation per vote
- **Quality Contributions**: Bonus reputation awarded by community

## 🔒 Security Considerations

- All sensitive operations require appropriate authorization checks
- Reputation cannot be gamed through simple manipulation
- Voting periods are enforced to prevent rushed decisions
- Contract upgrade mechanisms follow community governance

## 🙏 Acknowledgments

- **Stacks Foundation** for the blockchain infrastructure
- **Bitcoin Community** for providing the security layer
- **Open Source Contributors** who make projects like this possible
