//SPDX-License-Identifier: MIT

pragma solidity 0.8.13;

import {Script} from "forge-std/Script.sol";
import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {VUSD} from "../contracts/VUSD.sol";

contract DeployScript is Script {
    address _token = makeAddr("_token");
    function run() external returns (VUSD vusd) {
        vm.startBroadcast();
        vusd = new VUSD(_token);
        vm.stopBroadcast();
        return vusd;
    }
}
