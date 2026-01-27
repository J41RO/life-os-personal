# ⛓️ DeFi Integration Strategy: The Invisible Wallet

This module handles all "On-Chain" interactions, following the **Invisible Blockchain** philosophy.

## Architecture
- **Mode**: Hybrid (Off-chain Ledger + On-chain Settlement).
- **Wallet Type**: Account Abstraction (target) or Custodial (initial).
- **Network**: Service-based (hidden from user).

## Core Responsibilities (Future)
1.  **SmartAccountService**: Manage user Identity without exposing private keys.
2.  **TransactionRelayer**: Handle gas fees and submission.
3.  **ChainListener**: Update local DB based on chain events.

## Rules
- 🚫 Never show "0x..." addresses to non-technical users.
- 🚫 Never show raw gas costs (bundle or abstract allowed).
- ✅ Always maintain a local "Optimistic" state in SQLite.
