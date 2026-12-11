// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract CallTarget {
    uint256 public number;

    function setNumber(uint256 newNumber) external returns (uint256) {
        number = newNumber;
        return number;
    }
}

/// @notice Contract A calls contract B using low-level call and decodes the return data.
contract CallCaller {
    event CallResult(bool success, uint256 returnedNumber);

    function updateTarget(address target, uint256 newNumber)
        external returns (bool success, uint256 returnedNumber)
    {
        require(target.code.length > 0, "Target must be a contract");
        bytes memory result;
        (success, result) =
            target.call(abi.encodeWithSelector(CallTarget.setNumber.selector, newNumber));
        if (!success) {
            assembly { revert(add(result, 32), mload(result)) }
        }
        returnedNumber = abi.decode(result, (uint256));
        emit CallResult(success, returnedNumber);
    }
}
