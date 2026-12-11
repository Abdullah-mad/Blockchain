// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "forge-std/Script.sol";
import "@openzeppelin/contracts/proxy/ERC1967/ERC1967Proxy.sol";
import "../contracts/16-UUPSCounterV1.sol";

contract DeployUUPSCounter is Script {
    function run() external returns (ERC1967Proxy proxy) {
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");
        address owner = vm.addr(deployerPrivateKey);

        vm.startBroadcast(deployerPrivateKey);
        UUPSCounterV1 implementation = new UUPSCounterV1();
        bytes memory initData = abi.encodeCall(UUPSCounterV1.initialize, (owner));
        proxy = new ERC1967Proxy(address(implementation), initData);
        vm.stopBroadcast();
    }
}
