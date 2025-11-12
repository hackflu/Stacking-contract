// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import {Script} from "forge-std/Script.sol";
import {UpgradedStacking} from "../src/UpgradedStacking.sol";
import {Stacking} from "../src/Stacking.sol";
import {DevOpsTools} from "lib/foundry-devops/src/DevOpsTools.sol";
import {DeployScript} from "./DeployScript.s.sol";

contract DeployUpgradedScript is Script {
    function run() public returns (address) {
        address mostRecentDeployed = DevOpsTools.get_most_recent_deployment("ERC1967Proxy",block.chainid);
        return upgradeProxy(mostRecentDeployed);
    }

    function run(address proxyAddress) public returns (address) {
        return upgradeProxy(proxyAddress);
    }

    function upgradeProxy(address proxyAddress) internal returns (address) {
        vm.startBroadcast();
        UpgradedStacking newImplementation = new UpgradedStacking();
        Stacking(payable(proxyAddress)).upgradeToAndCall(
            address(newImplementation),
            ""
        );

        vm.stopBroadcast();

        return proxyAddress;
    }

    function upgradeTo(
        address proxyAddress,
        address newImplementation
    ) public returns (address) {
        vm.startBroadcast();

        Stacking(payable(proxyAddress)).upgradeToAndCall(newImplementation, "");

        vm.stopBroadcast();

        return proxyAddress;
    }
}
