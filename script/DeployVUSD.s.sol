//SPDX-License-Identifier: MIT

pragma solidity 0.8.13;

import {Script} from "forge-std/Script.sol";
import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {MockERC20} from "../src/MockERC20.sol";
import {VUSD} from "../contracts/VUSD.sol";

contract DeployScript is Script {
    function run() external returns (VUSD vusd, MockERC20 _merc20) {
        vm.startBroadcast();
        _merc20 = new MockERC20("Hubble USD", "HUSD");
        vusd = new VUSD(address(_merc20));
        vm.stopBroadcast();
        return (vusd, _merc20);
    }
}
