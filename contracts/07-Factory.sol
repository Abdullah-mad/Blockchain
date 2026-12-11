// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "./04-AbdullahToken.sol";
import "./06-MyNFT.sol";
import "./06-TokenToNFT.sol";

/// @title Factory
/// @notice Deploys a token, NFT collection, and marketplace for each creator.
contract Factory {
    uint256 public projectCount;

    struct Project {
        address creator;
        address tokenAddress;
        address nftAddress;
        address saleAddress;
        uint256 createdAt;
    }

    mapping(uint256 => Project) public projects;
    mapping(address => uint256[]) private creatorProjects;

    event ProjectCreated(
        uint256 indexed projectId,
        address indexed creator,
        address tokenAddress,
        address nftAddress,
        address saleAddress
    );

    function createProject(
        string calldata tokenName,
        string calldata tokenSymbol,
        uint256 initialSupply,
        string calldata nftName,
        string calldata nftSymbol,
        string calldata nftURI,
        uint256 nftPrice
    ) external returns (uint256 projectId) {
        require(initialSupply > 0 && nftPrice > 0, "Invalid supply or price");

        AbdullahToken token = new AbdullahToken(
            tokenName, tokenSymbol, initialSupply, msg.sender
        );
        MyNFT nft = new MyNFT(nftName, nftSymbol, address(this));
        TokenToNFT sale = new TokenToNFT(
            token, nft, nftURI, nftPrice, msg.sender, msg.sender
        );

        nft.transferOwnership(address(sale));

        projectId = ++projectCount;
        projects[projectId] = Project({
            creator: msg.sender,
            tokenAddress: address(token),
            nftAddress: address(nft),
            saleAddress: address(sale),
            createdAt: block.timestamp
        });
        creatorProjects[msg.sender].push(projectId);

        emit ProjectCreated(
            projectId, msg.sender, address(token), address(nft), address(sale)
        );
    }

    function getCreatorProjects(address creator) external view returns (uint256[] memory) {
        return creatorProjects[creator];
    }

    function getProject(uint256 projectId) external view returns (Project memory) {
        require(projectId > 0 && projectId <= projectCount, "Project not found");
        return projects[projectId];
    }
}
