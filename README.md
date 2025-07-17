# 🏗️ Decentralized Building Permit Registry

A blockchain-based solution for managing building permits using Stacks smart contracts.

## 🎯 Features

- NFT-based building permits with metadata
- Immutable permit records
- Inspector approval system
- Property-permit relationship tracking
- Permit transfers between owners

## 🔧 Contract Functions

### For Property Owners

- `submit-permit-application`: Submit new permit applications
- `transfer-permit`: Transfer permit ownership
- `get-permit`: View permit details
- `get-property-permits`: List all permits for a property

### For Administrators

- `register-inspector`: Add authorized inspectors
- `remove-inspector`: Remove inspector access
- `is-inspector`: Check if address is authorized inspector

### For Inspectors

- `approve-permit`: Approve pending permits
- `reject-permit`: Reject pending permits

## 🚀 Getting Started

1. Deploy the contract using Clarinet:
```bash
clarinet deploy
```

2. Submit a permit application:
```clarity
(contract-call? .building-permit-registry submit-permit-application "123-main-st" "residential" "ipfs://metadata")
```

3. Approve/Reject as inspector:
```clarity
(contract-call? .building-permit-registry approve-permit u1)
```

## 📝 Data Structures

- Permits: NFTs with associated metadata
- Property Records: Mapping of property IDs to permit lists
- Inspector Registry: Authorized permit approvers

## ⚖️ License

MIT License
```

Git commit message:
```
feat: Implement decentralized building permit registry with NFT-based permits
```

PR Title:
```
✨ MVP: Decentralized Building Permit Registry Smart Contract
```

PR Description:
```
This PR introduces the MVP for a decentralized building permit registry system using Clarity smart contracts.

Key Features:
- NFT-based permit issuance
- Inspector approval workflow
- Property-permit relationship tracking
- Permit ownership transfers
- Basic access control

The implementation focuses on core functionality while maintaining security and scalability. Ready for initial testing and feedback.