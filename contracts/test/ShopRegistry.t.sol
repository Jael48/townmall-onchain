// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test} from "forge-std/Test.sol";
import {ShopRegistry} from "../src/ShopRegistry.sol";

contract ShopRegistryTest is Test {
    ShopRegistry internal registry;

    address internal alice = address(0xA11CE);
    address internal bob = address(0xB0B);
    string internal constant SHOP = "jael-artisan-studio";
    string internal constant TOWN = "Lock Haven, PA";

    function setUp() public {
        registry = new ShopRegistry(address(this));
    }

    function testClaimShopRecordsOwnerTownAndUnverifiedState() public {
        vm.prank(alice);
        registry.claimShop(SHOP, TOWN);

        (address owner, string memory town, bool verified) = registry.getShop(SHOP);
        assertEq(owner, alice);
        assertEq(town, TOWN);
        assertFalse(verified);
        assertTrue(registry.isClaimed(SHOP));
    }

    function testDoubleClaimReverts() public {
        vm.prank(alice);
        registry.claimShop(SHOP, TOWN);

        vm.prank(bob);
        vm.expectRevert(abi.encodeWithSelector(ShopRegistry.AlreadyClaimed.selector, SHOP));
        registry.claimShop(SHOP, TOWN);
    }

    function testClaimRejectsEmptyShopIdAndTown() public {
        vm.expectRevert(ShopRegistry.EmptyShopId.selector);
        registry.claimShop("", TOWN);

        vm.expectRevert(ShopRegistry.EmptyTown.selector);
        registry.claimShop(SHOP, "");
    }

    function testOnlyAdminCanVerifyClaimedShop() public {
        vm.expectRevert(abi.encodeWithSelector(ShopRegistry.NotClaimed.selector, SHOP));
        registry.verifyShop(SHOP);

        vm.prank(alice);
        registry.claimShop(SHOP, TOWN);

        vm.prank(bob);
        vm.expectRevert();
        registry.verifyShop(SHOP);

        registry.verifyShop(SHOP);
        (,, bool verified) = registry.getShop(SHOP);
        assertTrue(verified);
    }

    function testAdminCanResetClaim() public {
        vm.prank(alice);
        registry.claimShop(SHOP, TOWN);
        registry.verifyShop(SHOP);

        registry.resetClaim(SHOP);
        assertFalse(registry.isClaimed(SHOP));
        (address owner, string memory town, bool verified) = registry.getShop(SHOP);
        assertEq(owner, address(0));
        assertEq(town, TOWN);
        assertFalse(verified);

        vm.prank(bob);
        registry.claimShop(SHOP, TOWN);
        (owner,,) = registry.getShop(SHOP);
        assertEq(owner, bob);
    }
}
