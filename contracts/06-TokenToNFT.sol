// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";
import "@openzeppelin/contracts/access/Ownable.sol";
import "./06-MyNFT.sol";

/// @title TokenToNFT
/// @notice Buyer pays ERC-20 tokens and receives one newly minted NFT.
contract TokenToNFT is Ownable {
    using SafeERC20 for IERC20;

    IERC20 public immutable paymentToken;
    MyNFT public immutable nftCollection;
    string public nftURI;
    uint256 public nftPrice;
    address public immutable creator;

    event NFTPurchased(address indexed buyer, uint256 indexed tokenId, uint256 price);

    constructor(
        IERC20 tokenAddress,
        MyNFT nftAddress,
        string memory tokenURI_,
        uint256 price,
        address projectCreator,
        address initialOwner
    ) Ownable(initialOwner) {
        require(address(tokenAddress) != address(0), "Invalid token");
        require(address(nftAddress) != address(0), "Invalid NFT");
        require(projectCreator != address(0), "Invalid creator");
        require(price > 0, "Price must be positive");
        paymentToken = tokenAddress;
        nftCollection = nftAddress;
        nftURI = tokenURI_;
        nftPrice = price;
        creator = projectCreator;
    }

    function buyNFT() external returns (uint256 tokenId) {
        paymentToken.safeTransferFrom(msg.sender, creator, nftPrice);
        tokenId = nftCollection.mint(msg.sender, nftURI);
        emit NFTPurchased(msg.sender, tokenId, nftPrice);
    }

    function updatePrice(uint256 newPrice) external onlyOwner {
        require(newPrice > 0, "Price must be positive");
        nftPrice = newPrice;
    }

    function updateURI(string calldata newURI) external onlyOwner {
        nftURI = newURI;
    }
}
