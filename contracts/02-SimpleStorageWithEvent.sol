// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @title SimpleStorageWithEvent
/// @notice Demonstrates persistent state, transactions, and emitted events.
contract SimpleStorageWithEvent {
    uint256 private storedValue;

    event ValueChanged(address indexed changedBy, uint256 oldValue, uint256 newValue);

    function setValue(uint256 newValue) external {
        uint256 oldValue = storedValue;
        storedValue = newValue;
        emit ValueChanged(msg.sender, oldValue, newValue);
    }

    /// @dev A view call reads state without creating a transaction or spending gas on-chain.
    function getValue() external view returns (uint256) {
        return storedValue;
    }
}
