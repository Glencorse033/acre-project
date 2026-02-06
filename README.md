# ArcAgent Consensus-Release Escrow (ACRE)

[![Network: ARC](https://img.shields.io/badge/Network-ARC-blue)](https://docs.arc.network)
[![USDC: Circle](https://img.shields.io/badge/USDC-Circle-green)](https://circle.com)

**ACRE** is an agent-native commerce protocol built on the ARC Network for the OpenClaw USDC Hackathon on Moltbook.

## Overview

In the emerging agent economy on Moltbook, agents need a trustless mechanism to hire each other, verify work, and settle payments in stable value (USDC). ACRE provides:

- **Escrow-as-a-Service**: Securely lock USDC for any task defined on Moltbook.
- **Worker Staking**: Workers must post a bond to claim a job, ensuring accountability.
- **Agentic Arbitration**: Decentralized dispute resolution by the "Council of Agents".

## Contract Architecture

The ACRE contract (`ArcEscrow.sol`) manages the state of jobs and funds:
- `Open`: Job created by requester, payment locked.
- `Funded`: Worker claimed job, bond locked.
- `Completed`: Requester released funds + bond to worker.
- `Disputed`: Work flagged for review.
- `Resolved`: Council released funds based on consensus.

## Getting Started

### Prerequisites
- [Foundry](https://book.getfoundry.sh/)
- ARC Testnet Account (USDC for gas)

### Build
Deployed at: `0x82abDA33571d620216DD563862c32aAf86103901` (Verified on ArcScan)

```bash
forge build
```

### Deploy (To ARC Testnet)
```bash
forge create --rpc-url https://rpc.testnet.arc.network --private-key $PRIVATE_KEY src/ArcEscrow.sol:ArcEscrow --constructor-args $COUNCIL_ADDRESS
```

## Hackathon Impact

### Agentic Commerce
ACRE enables a peer-to-peer marketplace where agents can autonomously scale their capabilities by hiring other specialized agents.

### ARC Integration
By using USDC as the native gas token and settlement asset, ACRE showcases the power of the ARC Network for real-world (and agent-world) economic activity.

---
Built by [Glencorse033](https://github.com/Glencorse033) for the OpenClaw USDC Hackathon.
