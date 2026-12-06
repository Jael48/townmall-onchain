"use client";

import shopData from "../data/shops.json";
import { FormEvent, useMemo, useState } from "react";
import {
  useAccount,
  useConnect,
  useDisconnect,
  useReadContract,
  useSwitchChain,
  useWriteContract,
  useWaitForTransactionReceipt,
} from "wagmi";
import { arbitrumSepolia } from "wagmi/chains";
import { isAddress, parseUnits } from "viem";
import {
  erc20Abi,
  shopRegistryAbi,
  townRewardsAbi,
} from "../lib/contracts";

type ShopListing = {
  id: string;
  name: string;
  town: string;
  owner?: string;
};

const registryAddress = process.env.NEXT_PUBLIC_SHOP_REGISTRY_ADDRESS ?? "";
const rewardsAddress = process.env.NEXT_PUBLIC_TOWN_REWARDS_ADDRESS ?? "";
const usdcAddress =
  process.env.NEXT_PUBLIC_USDC_ADDRESS ??
  "0x75faf114eafb1BDbe2F0316DF893fd58CE46AA4d";

const listings = shopData as ShopListing[];

export default function Home() {
  const { address, chainId, isConnected } = useAccount();
  const { connect, connectors, isPending: isConnecting } = useConnect();
  const { disconnect } = useDisconnect();
  const { switchChain, isPending: isSwitching } = useSwitchChain();
  const { writeContract, data: txHash, isPending: isWriting } = useWriteContract();
  const { isLoading: isConfirming, isSuccess: isConfirmed } =
    useWaitForTransactionReceipt({ hash: txHash });

  const [shopId, setShopId] = useState("");
  const [town, setTown] = useState("");
  const [amount, setAmount] = useState("1");
  const [points, setPoints] = useState("1");
  const [status, setStatus] = useState("");

  const contractsConfigured =
    isAddress(registryAddress) && isAddress(rewardsAddress) && isAddress(usdcAddress);
  const wrongNetwork = isConnected && chainId !== arbitrumSepolia.id;

  const townPoints = useReadContract({
    address: isAddress(rewardsAddress) ? rewardsAddress : undefined,
    abi: townRewardsAbi,
    functionName: "pointsInTown",
    args: address && town ? [address, town] : undefined,
    query: { enabled: contractsConfigured && Boolean(address && town) },
  });

  const groupedListings = useMemo(() => {
    return listings.reduce<Record<string, ShopListing[]>>((groups, shop) => {
      (groups[shop.town] ??= []).push(shop);
      return groups;
    }, {});
  }, []);

  function requireReady() {
    if (!contractsConfigured) {
      setStatus("Contract addresses are not configured.");
      return false;
    }
    if (!isConnected || !address) {
      setStatus("Connect a wallet first.");
      return false;
    }
    if (wrongNetwork) {
      setStatus("Switch to Arbitrum Sepolia (421614).");
      return false;
    }
    return true;
  }

  function claimShop(event: FormEvent) {
    event.preventDefault();
    if (!requireReady()) return;
    if (!shopId.trim() || !town.trim()) {
      setStatus("Shop ID and town are required.");
      return;
    }
    setStatus("");
    writeContract({
      address: registryAddress as `0x${string}`,
      abi: shopRegistryAbi,
      functionName: "claimShop",
      args: [shopId.trim(), town.trim()],
    });
  }

  function approveUsdc(event: FormEvent) {
    event.preventDefault();
    if (!requireReady()) return;
    setStatus("");
    writeContract({
      address: usdcAddress as `0x${string}`,
      abi: erc20Abi,
      functionName: "approve",
      args: [rewardsAddress as `0x${string}`, parseUnits(amount || "0", 6)],
    });
  }

  function payShop(event: FormEvent) {
    event.preventDefault();
    if (!requireReady()) return;
    if (!shopId.trim()) {
      setStatus("Shop ID is required.");
      return;
    }
    setStatus("");
    writeContract({
      address: rewardsAddress as `0x${string}`,
      abi: townRewardsAbi,
      functionName: "pay",
      args: [shopId.trim(), parseUnits(amount || "0", 6)],
    });
  }

  function redeemPoints(event: FormEvent) {
    event.preventDefault();
    if (!requireReady()) return;
    if (!shopId.trim()) {
      setStatus("Shop ID is required.");
      return;
    }
    setStatus("");
    writeContract({
      address: rewardsAddress as `0x${string}`,
      abi: townRewardsAbi,
      functionName: "redeem",
      args: [shopId.trim(), BigInt(points || "0")],
    });
  }

  return (
    <main>
      <header>
        <div>
          <p className="eyebrow">Townmall on-chain</p>
          <h1>Local payments. Shared town rewards.</h1>
        </div>
        {isConnected ? (
          <button type="button" onClick={() => disconnect()}>
            Disconnect {address?.slice(0, 6)}...{address?.slice(-4)}
          </button>
        ) : (
          <button
            type="button"
            disabled={isConnecting}
            onClick={() => connect({ connector: connectors[0] })}
          >
            {isConnecting ? "Connecting..." : "Connect wallet"}
          </button>
        )}
      </header>

      {wrongNetwork && (
        <section className="notice">
          <span>This app only supports Arbitrum Sepolia (421614).</span>
          <button type="button" disabled={isSwitching} onClick={() => switchChain({ chainId: 421614 })}>
            Switch network
          </button>
        </section>
      )}

      {!contractsConfigured && (
        <section className="notice">
          Contract addresses are not configured. Live actions remain disabled until deployment values are verified.
        </section>
      )}

      <section className="directory">
        <h2>Verified town shops</h2>
        {listings.length === 0 ? (
          <p className="empty">No public shop listings have been verified yet.</p>
        ) : (
          Object.entries(groupedListings).map(([townName, shops]) => (
            <div className="town" key={townName}>
              <h3>{townName}</h3>
              {shops.map((shop) => (
                <button
                  className="shop"
                  type="button"
                  key={shop.id}
                  onClick={() => {
                    setShopId(shop.id);
                    setTown(shop.town);
                  }}
                >
                  <strong>{shop.name}</strong>
                  <span>{shop.id}</span>
                </button>
              ))}
            </div>
          ))
        )}
      </section>

      <section className="actions">
        <form onSubmit={claimShop}>
          <h2>Claim shop</h2>
          <label>
            Shop ID
            <input value={shopId} onChange={(event) => setShopId(event.target.value)} placeholder="verified-shop-id" />
          </label>
          <label>
            Town
            <input value={town} onChange={(event) => setTown(event.target.value)} placeholder="Town, State" />
          </label>
          <button type="submit" disabled={isWriting || isConfirming}>Claim on-chain</button>
        </form>

        <form onSubmit={approveUsdc}>
          <h2>Approve USDC</h2>
          <label>
            Amount (USDC)
            <input value={amount} onChange={(event) => setAmount(event.target.value)} inputMode="decimal" />
          </label>
          <button type="submit" disabled={isWriting || isConfirming}>Approve</button>
        </form>

        <form onSubmit={payShop}>
          <h2>Pay shop</h2>
          <label>
            Shop ID
            <input value={shopId} onChange={(event) => setShopId(event.target.value)} placeholder="verified-shop-id" />
          </label>
          <label>
            Amount (USDC)
            <input value={amount} onChange={(event) => setAmount(event.target.value)} inputMode="decimal" />
          </label>
          <button type="submit" disabled={isWriting || isConfirming}>Pay exactly 1 test USDC</button>
        </form>

        <form onSubmit={redeemPoints}>
          <h2>Redeem points</h2>
          <label>
            Shop ID
            <input value={shopId} onChange={(event) => setShopId(event.target.value)} placeholder="same-town-shop-id" />
          </label>
          <label>
            Points
            <input value={points} onChange={(event) => setPoints(event.target.value)} inputMode="numeric" />
          </label>
          <p>
            Points in {town || "selected town"}:{" "}
            {townPoints.data !== undefined ? townPoints.data.toString() : "—"}
          </p>
          <button type="submit" disabled={isWriting || isConfirming}>Redeem</button>
        </form>
      </section>

      {(status || txHash) && (
        <section className="status">
          {status && <p>{status}</p>}
          {txHash && (
            <>
              <p>{isConfirmed ? "Transaction confirmed." : isConfirming ? "Waiting for confirmation..." : "Transaction submitted."}</p>
              <a
                href={`https://sepolia.arbiscan.io/tx/${txHash}`}
                target="_blank"
                rel="noreferrer"
              >
                View on Arbiscan Sepolia
              </a>
            </>
          )}
        </section>
      )}

      <footer>Network: Arbitrum Sepolia (421614)</footer>
    </main>
  );
}
