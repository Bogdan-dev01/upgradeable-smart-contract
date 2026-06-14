//SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

import {Test} from "forge-std/Test.sol";
import {DeployBox} from "../script/DeployBox.s.sol";
import {UpgradeBox} from "../script/UpgradeBox.s.sol";
import {BoxV2} from "../src/BoxV2.sol";


contract TestDeployAndUpgrade is Test {
    DeployBox deployer;
    UpgradeBox upgrader;
    address OWNER = makeAddr("owner");

    address public proxy;

    function setUp() public {
        deployer = new DeployBox();
        upgrader = new UpgradeBox();
        proxy = deployer.run();
    }

    function testProxyStartsAsV1() public {
        vm.expectRevert();
        BoxV2(proxy).setNumber(3);
    }

    function testUpgrader() public {
        BoxV2 boxv2 = new BoxV2();
        upgrader.upgradeBox(address(proxy), address(boxv2));

        uint256 expectedValue = 2;
        assertEq(expectedValue, BoxV2(proxy).version());

        uint256 expectedNumber = 7;
        BoxV2(proxy).setNumber(7);
        assertEq(expectedNumber, BoxV2(proxy).getNumber());
    }
}