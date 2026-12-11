// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "./16-UUPSCounterV1.sol";

/// @notice V2 keeps V1 storage and adds increment().
contract UUPSCounterV2 is UUPSCounterV1 {
    function increment() external onlyOwner {
        value += 1;
    }
}
