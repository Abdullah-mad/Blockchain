// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @title FundMe
/// @notice Accepts native coin contributions and lets only the deployer withdraw.
contract FundMe {
    address public immutable owner;
    mapping(address => uint256) public contributions;
    uint256 public totalContributed;
    bool private locked;

    event Funded(address indexed funder, uint256 amount);
    event Withdrawn(address indexed owner, uint256 amount);

    error OnlyOwner();
    error ZeroContribution();
    error TransferFailed();
    error ReentrantCall();

    constructor() {
        owner = msg.sender;
    }

    modifier onlyOwner() {
        if (msg.sender != owner) revert OnlyOwner();
        _;
    }

    modifier nonReentrant() {
        if (locked) revert ReentrantCall();
        locked = true;
        _;
        locked = false;
    }

    function fund() external payable {
        if (msg.value == 0) revert ZeroContribution();
        contributions[msg.sender] += msg.value;
        totalContributed += msg.value;
        emit Funded(msg.sender, msg.value);
    }

    function withdraw() external onlyOwner nonReentrant {
        uint256 amount = address(this).balance;
        (bool success, ) = payable(owner).call{value: amount}("");
        if (!success) revert TransferFailed();
        emit Withdrawn(owner, amount);
    }

    receive() external payable {
        if (msg.value == 0) revert ZeroContribution();
        contributions[msg.sender] += msg.value;
        totalContributed += msg.value;
        emit Funded(msg.sender, msg.value);
    }
}
