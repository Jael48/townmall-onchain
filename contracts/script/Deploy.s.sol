// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Script, console} from "forge-std/Script.sol";
import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {ShopRegistry} from "../src/ShopRegistry.sol";
import {TownRewards} from "../src/TownRewards.sol";

contract Deploy is Script {
    address internal constant USDC_ARBITRUM_SEPOLIA =
        0x75faf114eafb1BDbe2F0316DF893fd58CE46AA4d;

    function run() external {
        uint256 pk = vm.envUint("PRIVATE_KEY");
        address deployer = vm.addr(pk);

        vm.startBroadcast(pk);
        ShopRegistry registry = new ShopRegistry(deployer);
        TownRewards rewards = new TownRewards(IERC20(USDC_ARBITRUM_SEPOLIA), registry);
        vm.stopBroadcast();

        console.log("ShopRegistry", address(registry));
        console.log("TownRewards", address(rewards));
    }
}
