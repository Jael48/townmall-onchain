// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {SafeERC20} from "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";
import {ReentrancyGuard} from "@openzeppelin/contracts/utils/ReentrancyGuard.sol";
import {ShopRegistry} from "./ShopRegistry.sol";

contract TownRewards is ReentrancyGuard {
    using SafeERC20 for IERC20;

    uint256 public constant USDC_DECIMALS = 6;
    uint256 public constant POINTS_PER_USDC = 1;

    IERC20 public immutable usdc;
    ShopRegistry public immutable registry;

    mapping(address => mapping(string => uint256)) private _townPoints;

    event Paid(address indexed shopper, string shopId, string town, uint256 amount, uint256 pointsEarned);
    event Redeemed(address indexed shopper, string shopId, string town, uint256 points);

    error ShopNotClaimed(string shopId);
    error ZeroAmount();
    error InsufficientPoints(uint256 available, uint256 requested);

    constructor(IERC20 usdcToken, ShopRegistry shopRegistry) {
        usdc = usdcToken;
        registry = shopRegistry;
    }

    function pay(string calldata shopId, uint256 amount) external nonReentrant {
        if (amount == 0) revert ZeroAmount();
        if (!registry.isClaimed(shopId)) revert ShopNotClaimed(shopId);

        (address shopOwner, string memory town,) = registry.getShop(shopId);
        usdc.safeTransferFrom(msg.sender, shopOwner, amount);

        uint256 points = (amount / (10 ** USDC_DECIMALS)) * POINTS_PER_USDC;
        if (points > 0) {
            _townPoints[msg.sender][town] += points;
        }

        emit Paid(msg.sender, shopId, town, amount, points);
    }

    function redeem(string calldata shopId, uint256 points) external nonReentrant {
        if (points == 0) revert ZeroAmount();
        if (!registry.isClaimed(shopId)) revert ShopNotClaimed(shopId);

        (, string memory town,) = registry.getShop(shopId);
        uint256 available = _townPoints[msg.sender][town];
        if (points > available) revert InsufficientPoints(available, points);

        _townPoints[msg.sender][town] = available - points;
        emit Redeemed(msg.sender, shopId, town, points);
    }

    function pointsInTown(address shopper, string calldata town) external view returns (uint256) {
        return _townPoints[shopper][town];
    }
}
