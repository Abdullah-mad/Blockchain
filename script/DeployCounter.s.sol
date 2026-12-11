// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Script.sol";
import "../contracts/08-FoundryCounter.sol";

contract DeployCounter is Script {
    function run() external returns (FoundryCounter deployed) {
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");
        vm.startBroadcast(deployerPrivateKey);
        deployed = new FoundryCounter();
        vm.stopBroadcast();
    }
}
