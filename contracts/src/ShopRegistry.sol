// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";

contract ShopRegistry is Ownable {
    struct Shop {
        address owner;
        string town;
        bool verified;
        bool claimed;
    }

    mapping(string => Shop) private _shops;

    event ShopClaimed(string shopId, string town, address indexed owner);
    event ShopVerified(string shopId);
    event ShopClaimReset(string shopId, address indexed previousOwner);

    error AlreadyClaimed(string shopId);
    error NotClaimed(string shopId);
    error EmptyShopId();
    error EmptyTown();

    constructor(address initialOwner) Ownable(initialOwner) {}

    function claimShop(string calldata shopId, string calldata town) external {
        if (bytes(shopId).length == 0) revert EmptyShopId();
        if (bytes(town).length == 0) revert EmptyTown();

        Shop storage shop = _shops[shopId];
        if (shop.claimed) revert AlreadyClaimed(shopId);

        shop.owner = msg.sender;
        shop.town = town;
        shop.claimed = true;

        emit ShopClaimed(shopId, town, msg.sender);
    }

    function verifyShop(string calldata shopId) external onlyOwner {
        Shop storage shop = _shops[shopId];
        if (!shop.claimed) revert NotClaimed(shopId);
        shop.verified = true;
        emit ShopVerified(shopId);
    }

    function resetClaim(string calldata shopId) external onlyOwner {
        Shop storage shop = _shops[shopId];
        if (!shop.claimed) revert NotClaimed(shopId);

        address previous = shop.owner;
        shop.owner = address(0);
        shop.verified = false;
        shop.claimed = false;

        emit ShopClaimReset(shopId, previous);
    }

    function getShop(string calldata shopId)
        external
        view
        returns (address owner, string memory town, bool verified)
    {
        Shop storage shop = _shops[shopId];
        return (shop.owner, shop.town, shop.verified);
    }

    function isClaimed(string calldata shopId) external view returns (bool) {
        return _shops[shopId].claimed;
    }
}
