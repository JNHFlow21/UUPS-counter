// SPDX-License-Identifier: SEE LICENSE IN LICENSE
pragma solidity ^0.8.24;

import {Test} from "forge-std/Test.sol";
import {ERC1967Proxy} from "@openzeppelin/contracts/proxy/ERC1967/ERC1967Proxy.sol";

import {CounterV1} from "../src/counterv1.sol";
import {CounterV2} from "../src/counterv2.sol";

contract CounterUUPSTest is Test {
    address internal owner = address(0xA11CE);
    uint256 internal start = 10;

    function _deployV1Proxy() internal returns (CounterV1 counter, ERC1967Proxy proxy) {
        CounterV1 implV1 = new CounterV1();
        bytes memory initData = abi.encodeWithSelector(CounterV1.initialize.selector, owner, start);
        proxy = new ERC1967Proxy(address(implV1), initData);
        counter = CounterV1(address(proxy));
    }

    function test_deploy_and_basic() public {
        (CounterV1 counter, ) = _deployV1Proxy();

        assertEq(counter.get(), start);
        assertEq(counter.version(), "V1");

        vm.prank(owner);
        counter.increment();
        assertEq(counter.get(), start + 1);
    }

    function test_upgrade_to_v2_and_keep_state() public {
        (CounterV1 counterV1, ERC1967Proxy proxy) = _deployV1Proxy();

        // Do some state changes in V1
        vm.prank(owner);
        counterV1.increment();
        assertEq(counterV1.get(), start + 1);

        // Deploy V2 and upgrade via UUPS (onlyOwner)
        CounterV2 implV2 = new CounterV2();
        vm.prank(owner);
        counterV1.upgradeToAndCall(address(implV2), bytes(""));

        // Interact via V2 ABI on the same proxy address
        CounterV2 counterV2 = CounterV2(address(proxy));
        assertEq(counterV2.version(), "V2");

        // state preserved
        assertEq(counterV2.get(), start + 1);

        // new function works
        vm.prank(owner);
        counterV2.decrement();
        assertEq(counterV2.get(), start);
    }
}
