# BondPool

Trustless peer-to-peer lending on Stacks.

BondPool lets borrowers lock collateral and request STX loans. Lenders
fund requests they accept. Repayment releases collateral; default
triggers liquidation — entirely on-chain.

## Features

- Borrowers post STX collateral to open a loan request
- Lenders fund open requests with exact principal
- Fixed repayment = principal + interest (set at request time)
- Automatic liquidation after deadline passes without repayment
- No oracle — collateral and loan both in STX
- Simple two-party escrow, no pool mechanics

## State Machine
```
OPEN → FUNDED → REPAID
            └──→ LIQUIDATED
```

## Function Reference

- `request-loan(collateral, principal, interest, deadline-blocks)` — post a loan request
- `fund-loan(request-id)` — lender funds an open request
- `repay(request-id)` — borrower repays principal + interest
- `liquidate(request-id)` — claim collateral after deadline
- `cancel-request(request-id)` — borrower cancels unfunded request
- `get-request(id)` — read request details

## Security Considerations

- Collateral is locked in-contract immediately on request creation
- Lender cannot recover principal before deadline (all-or-nothing)
- Liquidation available to anyone after deadline (race condition acceptable by design)
- Interest rate set at creation; lender sees full terms before funding
