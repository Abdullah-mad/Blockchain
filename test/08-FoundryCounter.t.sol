// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "../contracts/08-FoundryCounter.sol";

contract FoundryCounterTest is Test {
    FoundryCounter internal counter;
    address internal alice = address(0xA11CE);

    function setUp() public {
        counter = new FoundryCounter();
    }

    function testOwnerCanSetNumber() public {
        counter.setNumber(42);
        assertEq(counter.number(), 42);
    }

    function testNonOwnerCannotSetNumber() public {
        vm.prank(alice);
        vm.expectRevert(FoundryCounter.NotOwner.selector);
        counter.setNumber(42);
    }

    function testOwnerCanIncrement() public {
        counter.setNumber(9);
        counter.increment();
        assertEq(counter.number(), 10);
    }
}
