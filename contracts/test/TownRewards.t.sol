// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test} from "forge-std/Test.sol";
import {ERC20} from "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import {ShopRegistry} from "../src/ShopRegistry.sol";
import {TownRewards} from "../src/TownRewards.sol";

contract MockUSDC is ERC20 {
    constructor() ERC20("Test USD Coin", "USDC") {}

    function decimals() public pure override returns (uint8) {
        return 6;
    }

    function mint(address to, uint256 amount) external {
        _mint(to, amount);
    }
}

contract TownRewardsTest is Test {
    ShopRegistry internal registry;
    TownRewards internal rewards;
    MockUSDC internal usdc;

    address internal alice = address(0xA11CE);
    address internal shopA = address(0x5A);
    address internal shopB = address(0x5B);

    string internal constant SHOP_A = "jael-artisan-studio";
    string internal constant SHOP_B = "squarehead-llc";
    string internal constant LOCK_HAVEN = "Lock Haven, PA";
    string internal constant OTHER_TOWN = "Unverified town (test fixture)";

    function setUp() public {
        registry = new ShopRegistry(address(this));
        usdc = new MockUSDC();
        rewards = new TownRewards(usdc, registry);

        vm.prank(shopA);
        registry.claimShop(SHOP_A, LOCK_HAVEN);
        vm.prank(shopB);
        registry.claimShop(SHOP_B, LOCK_HAVEN);

        usdc.mint(alice, 1_000e6);
        vm.prank(alice);
        usdc.approve(address(rewards), type(uint256).max);
    }

    function testPayMovesUsdcDirectlyAndMintsTownPoints() public {
        vm.prank(alice);
        rewards.pay(SHOP_A, 50e6);

        assertEq(usdc.balanceOf(shopA), 50e6);
        assertEq(usdc.balanceOf(address(rewards)), 0);
        assertEq(usdc.balanceOf(alice), 950e6);
        assertEq(rewards.pointsInTown(alice, LOCK_HAVEN), 50);
    }

    function testPayUnclaimedShopReverts() public {
        vm.prank(alice);
        vm.expectRevert(abi.encodeWithSelector(TownRewards.ShopNotClaimed.selector, "ghost-shop"));
        rewards.pay("ghost-shop", 1e6);
    }

    function testZeroPaymentReverts() public {
        vm.prank(alice);
        vm.expectRevert(TownRewards.ZeroAmount.selector);
        rewards.pay(SHOP_A, 0);
    }

    function testSubDollarPaymentMintsNoWholeUsdcPoints() public {
        vm.prank(alice);
        rewards.pay(SHOP_A, 500_000);

        assertEq(usdc.balanceOf(shopA), 500_000);
        assertEq(rewards.pointsInTown(alice, LOCK_HAVEN), 0);
    }

    function testRedeemAtAnotherShopInSameTownWorks() public {
        vm.prank(alice);
        rewards.pay(SHOP_A, 30e6);

        vm.prank(alice);
        rewards.redeem(SHOP_B, 20);

        assertEq(rewards.pointsInTown(alice, LOCK_HAVEN), 10);
    }

    function testRedeemInDifferentTownFails() public {
        vm.prank(shopB);
        registry.claimShop("other-town-shop", OTHER_TOWN);

        vm.prank(alice);
        rewards.pay(SHOP_A, 30e6);

        vm.prank(alice);
        vm.expectRevert(abi.encodeWithSelector(TownRewards.InsufficientPoints.selector, 0, 5));
        rewards.redeem("other-town-shop", 5);
    }

    function testRedeemMoreThanBalanceReverts() public {
        vm.prank(alice);
        rewards.pay(SHOP_A, 3e6);

        vm.prank(alice);
        vm.expectRevert(abi.encodeWithSelector(TownRewards.InsufficientPoints.selector, 3, 10));
        rewards.redeem(SHOP_B, 10);
    }
}
