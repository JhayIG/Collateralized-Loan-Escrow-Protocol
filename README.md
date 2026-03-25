# BondPool – Collateralized Peer-to-Peer Loan Escrow

BondPool is a decentralized lending protocol built with Clarity for the Stacks blockchain. It enables trustless, peer-to-peer lending using STX as both collateral and loan currency — without relying on price oracles.

---

## Features

* Fully collateralized loans (no oracle risk)
* Peer-to-peer lending (no intermediaries)
* On-chain enforcement of loan terms
* Automatic liquidation on default
* Built-in analytics and reputation tracking
* Configurable protocol parameters

---

## Architecture

The system is composed of 4 smart contracts:

### 1. Core Contract

**bondpool.clar**

Handles:

* Loan creation
* Funding
* Repayment
* Liquidation
* Cancellation

---

### 2. Config Contract

**bondpool-config.clar**

Manages:

* Protocol fees
* Minimum collateral requirements
* Maximum loan duration
* Admin controls

---

### 3. Stats Contract

**bondpool-stats.clar**

Tracks:

* Total loans issued
* Total lending volume
* Total liquidations

---

### 4. Reputation Contract

**bondpool-reputation.clar**

Tracks borrower history:

* Successful repayments
* Defaults

---

## Loan Lifecycle

1. **Request Loan**

   * Borrower locks collateral
   * Defines loan terms (principal, interest, deadline)

2. **Fund Loan**

   * Lender funds the loan
   * Borrower receives principal

3. **Repay Loan**

   * Borrower repays principal + interest
   * Collateral is returned

4. **Default & Liquidation**

   * If deadline passes
   * Lender claims collateral

5. **Cancel Request**

   * Borrower cancels before funding

---

## Key Concepts

### Collateral Safety

All loans are overcollateralized in STX, eliminating the need for price feeds.

### No Oracle Dependency

Since collateral and loan asset are the same (STX), no external pricing is required.

### Deterministic Execution

All outcomes are enforced by smart contract logic.

---

## Risks

* Smart contract bugs
* Economic inefficiencies (overcollateralization)
* Low liquidity in early stages

---

## Example Flow

1. Borrower locks 1000 STX as collateral
2. Requests 500 STX loan with 50 STX interest
3. Lender funds loan
4. Borrower repays 550 STX before deadline
5. Collateral is returned

If borrower fails → lender claims 1000 STX collateral

---

## Future Improvements

* Partial repayments
* Multi-lender pools
* NFT-based loan positions
* Frontend dashboard
* Interest rate markets
* Delegated lending

---

## Deployment

1. Deploy contracts in order:

   * bondpool-config.clar
   * bondpool-stats.clar
   * bondpool-reputation.clar
   * bondpool.clar

2. Update contract references if needed

3. Initialize parameters

---

## Contribution

Pull requests and audits are welcome.

---

## Summary

BondPool provides a simple, secure, and oracle-free way to facilitate lending on Stacks using pure smart contract guarantees.
