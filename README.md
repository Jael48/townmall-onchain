# Townmall On-Chain

A USDC checkout and shared town loyalty layer for independent shops, built on
Townmall's directory of 440+ real local businesses.

## The problem

A town's independent shops have no shared way to take digital payment and no way to reward
repeat customers across businesses. Square holds the money, the platform holds the data, and
loyalty programs stop at the door of one shop. Meanwhile shoppers who want to pay in stablecoins
have nowhere local to spend them.

## How it works

1. **Shop claim.** A shop owner claims their listing from a wallet and gets an on-chain record.
2. **USDC pay.** A shopper pays a shop in test USDC straight from their own wallet to the
   shop's wallet. The platform never holds funds.
3. **Town rewards.** A shopper earns points at one shop and spends them at any other claimed
   shop in the same town. Points are per town and non-transferable.

## Stack

- Solidity 0.8.24, Foundry, OpenZeppelin
- Next.js App Router, TypeScript, wagmi, viem
- Arbitrum Sepolia (421614), Circle test USDC

## Contracts

| Contract | Address |
|---|---|
| ShopRegistry | `SHOP_REGISTRY_ADDRESS` |
| TownRewards | `TOWN_REWARDS_ADDRESS` |
| Test USDC | `0x75faf114eafb1BDbe2F0316DF893fd58CE46AA4d` |

## Live demo

`DEMO_URL`

## Run locally

```bash
cd contracts
forge install foundry-rs/forge-std --no-commit
forge install OpenZeppelin/openzeppelin-contracts --no-commit
forge test

cd ..
npm install
npm run build
npm run dev
```

Copy `.env.example` to `.env.local` for local configuration. Never place a private
key in this file or commit it. Contract actions stay disabled until verified
deployment addresses are set.
