// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "@openzeppelin/contracts/token/ERC721/extensions/ERC721URIStorage.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

/// @title MyNFT
/// @notice ERC-721 collection used by the NFT marketplace and factory assignments.
contract MyNFT is ERC721URIStorage, Ownable {
    uint256 public nextTokenId = 1;

    constructor(string memory nftName, string memory nftSymbol, address initialOwner)
        ERC721(nftName, nftSymbol)
        Ownable(initialOwner)
    {
        require(initialOwner != address(0), "Invalid owner");
    }

    function mint(address to, string calldata uri) external onlyOwner returns (uint256 tokenId) {
        require(to != address(0), "Mint to zero address");
        tokenId = nextTokenId++;
        _safeMint(to, tokenId);
        _setTokenURI(tokenId, uri);
    }
}
