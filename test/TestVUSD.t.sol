//SPDX-License-Identifier: MIT
pragma solidity ^0.8.9;

import {VUSD} from "../contracts/VUSD.sol";
import {DeployScript} from "../script/DeployVUSD.s.sol";
import {Test} from "forge-std/Test.sol";

contract TestVUSD is Test {
    /*//////////////////////////////////////////////////////////////
                             STATE VARIABLE
    //////////////////////////////////////////////////////////////*/

    VUSD vusd;
    DeployScript deploy;
    address spider = makeAddr("spider");
    uint256 constant INITIAL_AMOUNT = 1e18; //1 ehter

    /*//////////////////////////////////////////////////////////////
                          FUNDAMENTAL FUNCTION
    //////////////////////////////////////////////////////////////*/
    function setUp() public {
        deploy = new DeployScript();
        vusd = deploy.run();
    }

    /*test function
    1. init
    2. mintWithReverse
    3. withdraw
    4. processWithdrawals
    5. decimals
    6. setMaxWithdrawalProcesses
    */

    /**
    @dev to test the init() function
    this function's moto is to set Token's name and symbol for the contract VUSD
    */
    function testinit() public {
        vm.startPrank(spider);
        //Arrange
        uint256 beforemaxWithdrawalProcesses = vusd.maxWithdrawalProcesses();
        uint256 aftermaxWithdrawalProcess;
        //Act
        vusd.init(address(spider));
        aftermaxWithdrawalProcess = vusd.maxWithdrawalProcesses();
        //Assert
        assertEq(vusd.governance(), address(spider));
        assertEq(vusd.name(), "Hubble USD");
        assertEq(
            aftermaxWithdrawalProcess,
            100,
            "The initialization not passed"
        );
        vm.stopPrank();
    }
}
