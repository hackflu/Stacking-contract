// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import {Test, console} from "forge-std/Test.sol";
import {DeployScript} from "../../script/DeployScript.s.sol";
import {Stacking} from "../../src/Stacking.sol";

contract DeployScriptTest is Test {
    DeployScript deploy;
    address payable proxy;
    address public user = makeAddr("user");

    function setUp() external {
        deploy = new DeployScript();
        proxy = payable(deploy.run());
    }

    function testVersion() public {
        assertEq(Stacking(proxy).version(), 1);
    }

    function testProxyAddressNotEqualZero() public {
        assert(proxy != address(0));
    }
}
