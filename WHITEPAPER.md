# HookPad

## Uniswap V4 Hook Launchpad — Bonding Curve + Token=LP + Bounty Economy

**Whitepaper v1.1 — June 2026**

*"Launch without capital. Earn by holding. Build through volume."*

---

## Abstract

HookPad is a Uniswap V4-native token launchpad. Creators launch tokens with **zero initial liquidity** — free to deploy, only gas costs. Community buys on a bonding curve drive toward a **$25K market cap threshold**, at which point liquidity auto-migrates to a Uniswap V4 pool with a custom Hook.

Every trade splits 1%: **0.5% to LP holders**, **0.3% to a community bounty treasury**, and **0.2% to protocol**. Holding the token *is* holding the LP position — no staking, no wrapping. Inspired by Prism (0xsolazy), HookPad adds bonding curve launch + community-funded bounties.

---

## Core Mechanics

### Bonding Curve → $25K MCap → Auto-Bond

| Parameter | Value |
|-----------|-------|
| Total supply | 5,000 tokens |
| Curve allocation | 4,000 (80%) |
| LP reserve | 1,000 (20%) |
| Bonding threshold | $25,000 MCap |
| Starting price | ~$0.50/token |
| Bonding price | $5.00/token |
| Deploy fee | Free (gas only) |

### Token = LP Position (Prism-inspired)

Hold 3 tokens = own 3 NFT LP positions. Each earns pro-rata share of all swap fees. Sell past an integer boundary = NFT burned permanently, art destroyed forever.

### Fee Split (1% per trade)

| Share | Rate | Destination |
|-------|------|-------------|
| LP Holders | 0.5% | Auto-accrued, claimable anytime |
| Bounty Treasury | 0.3% | Funds community tasks |
| Protocol | 0.2% | Sustains HookPad |

### Bounty Marketplace

Trade fees fund a bounty treasury. Community creates bounties: development, art, audits, marketing — all paid by volume, not by fundraising.

---

## Smart Contract Architecture

```
HookPadFactory
    ├── BondingCurve.sol      (constant-product AMM)
    ├── HookPadToken.sol      (ERC-20)
    ├── HookPadHook.sol       (Uniswap V4 Hook)
    ├── PositionManager.sol   (ERC-721 LP NFTs)
    ├── Accumulator.sol       (fee tracking)
    ├── BountyMarket.sol      (bounty create/work/pay)
    ├── BountyTreasury.sol    (escrow)
    └── ReputationRegistry.sol (soulbound)
```

---

## Comparison

| | Pump.fun | Prism | HookPad |
|---|---|---|---|
| No initial LP | Yes | No | **Yes** |
| Bonding curve | Yes | No | **Yes** |
| Token = LP | No | Yes | **Yes** |
| V4 Hook | No | Yes | **Yes** |
| Bounty marketplace | No | No | **Yes** |
| Deploy fee | Free | N/A | **Free** |
| NFT burn scarcity | No | Yes | **Yes** |

---

## Roadmap

- **Q3 2026** — Smart contracts, Sepolia testnet, pilot launches
- **Q4 2026** — Mainnet, Bounty Marketplace, Base L2
- **Q1 2027** — Governance, analytics, 200+ projects
- **Q2 2027** — Multi-chain, SDK, 1000+ projects

---

*Inspired by Prism (0xsolazy/prism). Built for Uniswap V4.*
