// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

/// @title AbdullahToken
/// @notice ERC-20 assignment token. initialSupply is expressed in whole tokens.
contract AbdullahToken is ERC20, Ownable {
    constructor(
        string memory tokenName,
        string memory tokenSymbol,
        uint256 initialSupply,
        address initialOwner
    ) ERC20(tokenName, tokenSymbol) Ownable(initialOwner) {
        require(initialOwner != address(0), "Invalid initial owner");
        _mint(initialOwner, initialSupply * 10 ** decimals());
    }
}
