// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @notice Minimal ERC-20-like token with bridge-only minting and allowance-based burning.
contract BridgeableToken {
    string public constant name = "Bridgeable Token";
    string public constant symbol = "BRG";
    uint8 public constant decimals = 18;
    uint256 public totalSupply;
    address public owner;
    address public bridge;

    mapping(address => uint256) public balanceOf;
    mapping(address => mapping(address => uint256)) public allowance;

    event Transfer(address indexed from, address indexed to, uint256 amount);
    event Approval(address indexed owner, address indexed spender, uint256 amount);
    event BridgeUpdated(address indexed bridge);

    modifier onlyOwner() { require(msg.sender == owner, "Only owner"); _; }

    constructor(uint256 initialSupply) {
        owner = msg.sender;
        totalSupply = initialSupply;
        balanceOf[msg.sender] = initialSupply;
        emit Transfer(address(0), msg.sender, initialSupply);
    }

    function setBridge(address newBridge) external onlyOwner {
        require(newBridge != address(0), "Zero bridge");
        bridge = newBridge;
        emit BridgeUpdated(newBridge);
    }

    function approve(address spender, uint256 amount) external returns (bool) {
        allowance[msg.sender][spender] = amount;
        emit Approval(msg.sender, spender, amount);
        return true;
    }

    function transfer(address to, uint256 amount) external returns (bool) {
        _transfer(msg.sender, to, amount);
        return true;
    }

    function burnFrom(address account, uint256 amount) external {
        require(msg.sender == bridge, "Only bridge");
        uint256 permitted = allowance[account][msg.sender];
        require(permitted >= amount, "Allowance too low");
        require(balanceOf[account] >= amount, "Balance too low");
        allowance[account][msg.sender] = permitted - amount;
        balanceOf[account] -= amount;
        totalSupply -= amount;
        emit Transfer(account, address(0), amount);
    }

    function mint(address to, uint256 amount) external {
        require(msg.sender == bridge, "Only bridge");
        require(to != address(0), "Zero recipient");
        totalSupply += amount;
        balanceOf[to] += amount;
        emit Transfer(address(0), to, amount);
    }

    function _transfer(address from, address to, uint256 amount) internal {
        require(to != address(0), "Zero recipient");
        require(balanceOf[from] >= amount, "Balance too low");
        balanceOf[from] -= amount;
        balanceOf[to] += amount;
        emit Transfer(from, to, amount);
    }
}

/// @notice Deploy one instance per chain; configure the trusted relayer and token.
contract CustomCrossChainBridge {
    BridgeableToken public immutable token;
    address public owner;
    address public relayer;
    mapping(bytes32 => bool) public processedTransferIds;

    event TransferInitiated(bytes32 indexed transferId, address indexed sender, address indexed recipient, uint256 amount, uint256 destinationChainId);
    event TransferCompleted(bytes32 indexed transferId, address indexed recipient, uint256 amount);

    modifier onlyOwner() { require(msg.sender == owner, "Only owner"); _; }
    modifier onlyRelayer() { require(msg.sender == relayer, "Only relayer"); _; }

    constructor(address tokenAddress, address trustedRelayer) {
        require(tokenAddress != address(0) && trustedRelayer != address(0), "Zero address");
        token = BridgeableToken(tokenAddress);
        owner = msg.sender;
        relayer = trustedRelayer;
    }

    function setRelayer(address newRelayer) external onlyOwner {
        require(newRelayer != address(0), "Zero relayer");
        relayer = newRelayer;
    }

    function initiateTransfer(bytes32 transferId, address recipient, uint256 amount, uint256 destinationChainId) external {
        require(transferId != bytes32(0) && recipient != address(0), "Invalid transfer");
        require(amount > 0 && destinationChainId != block.chainid, "Invalid amount or chain");
        require(!processedTransferIds[transferId], "Transfer ID used");
        processedTransferIds[transferId] = true;
        token.burnFrom(msg.sender, amount);
        emit TransferInitiated(transferId, msg.sender, recipient, amount, destinationChainId);
    }

    function completeTransfer(bytes32 transferId, address recipient, uint256 amount) external onlyRelayer {
        require(transferId != bytes32(0) && recipient != address(0) && amount > 0, "Invalid transfer");
        require(!processedTransferIds[transferId], "Transfer already processed");
        processedTransferIds[transferId] = true;
        token.mint(recipient, amount);
        emit TransferCompleted(transferId, recipient, amount);
    }
}
