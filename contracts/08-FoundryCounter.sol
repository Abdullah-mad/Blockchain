// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract FoundryCounter {
    address public immutable owner;
    uint256 public number;

    error NotOwner();

    constructor() {
        owner = msg.sender;
    }

    function setNumber(uint256 newNumber) external {
        if (msg.sender != owner) revert NotOwner();
        number = newNumber;
    }

    function increment() external {
        if (msg.sender != owner) revert NotOwner();
        number += 1;
    }
}
