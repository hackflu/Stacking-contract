// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import {Test, console} from "forge-std/Test.sol";
import {DeployUpgradedScript} from "../../script/DeployUpgradedScript.s.sol";
import {DeployScript} from "../../script/DeployScript.s.sol";
import {UpgradedStacking} from "../../src/UpgradedStacking.sol";
import {Stacking} from "../../src/Stacking.sol";

contract DeployUpgradeScriptTest is Test {
    DeployUpgradedScript upgradedContract;
    DeployScript deployScript;
    address public proxy;
    address payable public upgradedProxy;

    function setUp() external {
        deployScript = new DeployScript();
        proxy = deployScript.run();
        console.log("Initial proxy deployed at:", proxy);

        upgradedContract = new DeployUpgradedScript();
        upgradedProxy = payable(upgradedContract.run(proxy));
        console.log("Upgraded proxy at:", upgradedProxy);
    }

    function testUpgradeTo() public {
        UpgradedStacking upgrade = new UpgradedStacking();
        address _proxy = upgradedContract.upgradeTo(proxy, address(upgrade));
        assertEq(_proxy, proxy);
    }

    function testVersion() public {
        assertEq(UpgradedStacking(upgradedProxy).version(), 2);
    }

    function testUpgradePreservesProxyAddress() public {
        assertEq(upgradedProxy, proxy);
    }

    function testInitialVersionBeforeUpgrade() public {
        address freshProxy = deployScript.run();
        assertEq(Stacking(payable(freshProxy)).version(), 1);

        address upgradedFresh = upgradedContract.run(freshProxy);
        assertEq(UpgradedStacking(payable(upgradedFresh)).version(), 2);
    }

    // function testRun() public {
    //     address freshProxy = deployScript.run();
    //     assertEq(Stacking(payable(freshProxy)).version(), 1);

    //     address upgradedFresh = upgradedContract.run();
    //     assertEq(UpgradedStacking(payable(upgradedFresh)).version(), 2);
    // }
}
