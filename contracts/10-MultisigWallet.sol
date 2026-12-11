// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @title MultisigWallet
/// @notice A 2-of-N wallet. Each owner can confirm a transaction once.
contract MultisigWallet {
    struct Transaction {
        address payable to;
        uint256 value;
        bytes data;
        bool executed;
        uint256 confirmations;
    }

    address[] public owners;
    mapping(address => bool) public isOwner;
    mapping(uint256 => mapping(address => bool)) public isConfirmed;
    Transaction[] public transactions;
    uint256 public immutable requiredApprovals;

    event TransactionSubmitted(uint256 indexed txId, address indexed proposer, address to, uint256 value);
    event TransactionConfirmed(uint256 indexed txId, address indexed owner);
    event TransactionExecuted(uint256 indexed txId);

    error NotOwner();
    error InvalidOwners();
    error InvalidTransaction();
    error AlreadyConfirmed();
    error AlreadyExecuted();
    error NotEnoughApprovals();
    error ExecutionFailed();

    modifier onlyOwner() {
        if (!isOwner[msg.sender]) revert NotOwner();
        _;
    }

    constructor(address[] memory initialOwners, uint256 approvalsRequired) {
        if (initialOwners.length == 0 || approvalsRequired == 0 || approvalsRequired > initialOwners.length) {
            revert InvalidOwners();
        }
        for (uint256 i; i < initialOwners.length; ++i) {
            address account = initialOwners[i];
            if (account == address(0) || isOwner[account]) revert InvalidOwners();
            isOwner[account] = true;
            owners.push(account);
        }
        requiredApprovals = approvalsRequired;
    }

    receive() external payable {}

    function submit(address payable to, uint256 value, bytes calldata data)
        external onlyOwner returns (uint256 txId)
    {
        if (to == address(0)) revert InvalidTransaction();
        txId = transactions.length;
        transactions.push(Transaction(to, value, data, false, 0));
        emit TransactionSubmitted(txId, msg.sender, to, value);
        _confirm(txId);
    }

    function confirm(uint256 txId) external onlyOwner {
        _confirm(txId);
    }

    function _confirm(uint256 txId) internal {
        if (txId >= transactions.length) revert InvalidTransaction();
        Transaction storage txn = transactions[txId];
        if (txn.executed) revert AlreadyExecuted();
        if (isConfirmed[txId][msg.sender]) revert AlreadyConfirmed();
        isConfirmed[txId][msg.sender] = true;
        txn.confirmations += 1;
        emit TransactionConfirmed(txId, msg.sender);
    }

    function execute(uint256 txId) external onlyOwner {
        if (txId >= transactions.length) revert InvalidTransaction();
        Transaction storage txn = transactions[txId];
        if (txn.executed) revert AlreadyExecuted();
        if (txn.confirmations < requiredApprovals) revert NotEnoughApprovals();
        txn.executed = true;
        (bool ok, ) = txn.to.call{value: txn.value}(txn.data);
        if (!ok) revert ExecutionFailed();
        emit TransactionExecuted(txId);
    }

    function getTransactionCount() external view returns (uint256) {
        return transactions.length;
    }
}
