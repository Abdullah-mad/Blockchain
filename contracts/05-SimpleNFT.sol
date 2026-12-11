// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC721/ERC721.sol";

/// @title SimpleNFT
/// @notice Anyone may mint; each token ID is unique and ownership is tracked by ERC-721.
contract SimpleNFT is ERC721 {
    uint256 public nextTokenId = 1;

    constructor() ERC721("Assignment NFT", "ANFT") {}

    function mint(address to) external returns (uint256 tokenId) {
        require(to != address(0), "Mint to zero address");
        tokenId = nextTokenId++;
        _safeMint(to, tokenId);
    }
}
