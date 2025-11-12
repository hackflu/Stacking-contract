// SPDX-License-Identifier: MIT

pragma solidity ^0.8.19;

import {Script} from "forge-std/Script.sol";
import {Stacking} from "../src/Stacking.sol";
import {ERC1967Proxy} from "@openzeppelin-contracts/contracts/proxy/ERC1967/ERC1967Proxy.sol";

contract DeployScript is Script {
    function run() external returns (address) {
        vm.startBroadcast();
        address proxy = deployScript();
        vm.stopBroadcast();
        return proxy;
    }

    function deployScript() public returns (address) {
        Stacking stake = new Stacking();
        ERC1967Proxy proxy = new ERC1967Proxy(address(stake), "");
        return address(proxy);
    }
}
