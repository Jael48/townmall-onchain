export const shopRegistryAbi = [
  {
    type: "function",
    name: "claimShop",
    stateMutability: "nonpayable",
    inputs: [
      { name: "shopId", type: "string" },
      { name: "town", type: "string" },
    ],
    outputs: [],
  },
] as const;

export const townRewardsAbi = [
  {
    type: "function",
    name: "pay",
    stateMutability: "nonpayable",
    inputs: [
      { name: "shopId", type: "string" },
      { name: "amount", type: "uint256" },
    ],
    outputs: [],
  },
  {
    type: "function",
    name: "redeem",
    stateMutability: "nonpayable",
    inputs: [
      { name: "shopId", type: "string" },
      { name: "points", type: "uint256" },
    ],
    outputs: [],
  },
  {
    type: "function",
    name: "pointsInTown",
    stateMutability: "view",
    inputs: [
      { name: "shopper", type: "address" },
      { name: "town", type: "string" },
    ],
    outputs: [{ name: "", type: "uint256" }],
  },
] as const;

export const erc20Abi = [
  {
    type: "function",
    name: "approve",
    stateMutability: "nonpayable",
    inputs: [
      { name: "spender", type: "address" },
      { name: "amount", type: "uint256" },
    ],
    outputs: [{ name: "", type: "bool" }],
  },
] as const;
