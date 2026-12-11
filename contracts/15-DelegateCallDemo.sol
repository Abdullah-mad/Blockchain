// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @dev Storage layout must match DelegateCallProxy exactly.
contract DelegateCallLogic {
    uint256 public number;
    address public lastCaller;

    event LogicExecuted(address indexed caller, uint256 newNumber);

    function setNumber(uint256 newNumber) external {
        number = newNumber;
        lastCaller = msg.sender;
        emit LogicExecuted(msg.sender, newNumber);
    }
}

contract DelegateCallProxy {
    // Keep these slots in exactly the same order and types as DelegateCallLogic.
    uint256 public number;
    address public lastCaller;

    function run(address logic, uint256 newNumber) external returns (bool, bytes memory) {
        require(logic.code.length > 0, "Logic must be a contract");
        (bool success, bytes memory result) =
            logic.delegatecall(abi.encodeWithSelector(DelegateCallLogic.setNumber.selector, newNumber));
        if (!success) {
            assembly { revert(add(result, 32), mload(result)) }
        }
        return (success, result);
    }
}
