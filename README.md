# 🏗️ Decentralized Building Permit Registry

A blockchain-based solution for managing building permits using Stacks smart contracts.

## 🎯 Features

- NFT-based building permits with metadata
- Immutable permit records
- Inspector approval system
- Property-permit relationship tracking
- Permit transfers between owners
- Violation tracking and reporting system
- Permit revocation capabilities
- Fee-based permit submissions for enhanced economic incentives
- Permit appeal system for challenging rejections or revocations

## 🔧 Contract Functions

### For Property Owners

- `submit-permit-application`: Submit new permit applications
- `submit-permit-application-with-fee`: Submit permit applications with STX fee payment
- `transfer-permit`: Transfer permit ownership
- `get-permit`: View permit details
- `get-property-permits`: List all permits for a property
- `get-violation-count`: Check violation history for a permit
- `submit-appeal`: Submit an appeal for rejected or revoked permits
- `get-appeal`: View appeal details

### For Administrators

- `register-inspector`: Add authorized inspectors
- `remove-inspector`: Remove inspector access
- `is-inspector`: Check if address is authorized inspector

### For Inspectors

- `approve-permit`: Approve pending permits
- `reject-permit`: Reject pending permits
- `report-violation`: Record compliance violations on approved permits
- `revoke-permit`: Revoke approved permits for serious issues
- `approve-appeal`: Approve an appeal and restore permit status
- `reject-appeal`: Reject an appeal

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

- Permits: NFTs with associated metadata including violation tracking
- Property Records: Mapping of property IDs to permit lists
- Inspector Registry: Authorized permit approvers
- Appeals Registry: Tracking appeals for rejected or revoked permits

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