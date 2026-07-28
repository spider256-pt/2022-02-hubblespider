//SPDX-License-Identifier: MIT
pragma solidity ^0.8.9;

import {VUSD} from "../contracts/VUSD.sol";
import {DeployScript} from "../script/DeployVUSD.s.sol";
import {MockERC20} from "../src/MockERC20.sol";
import {Test, console} from "forge-std/Test.sol";

contract TestVUSD is Test {
    /*//////////////////////////////////////////////////////////////
                             STATE VARIABLE
    //////////////////////////////////////////////////////////////*/
    MockERC20 _merc20;
    VUSD vusd;
    DeployScript deploy;
    address spider = makeAddr("spider");
    address void = makeAddr("void");
    uint256 constant INITIAL_AMOUNT = 1e18; //1 ehter

    /*//////////////////////////////////////////////////////////////
                                MODIFIER
    //////////////////////////////////////////////////////////////*/

    modifier _minit() {
        vm.startPrank(spider);
        vusd.init(address(spider));
        _;
        vm.stopPrank();
    }

    /*//////////////////////////////////////////////////////////////
                          FUNDAMENTAL FUNCTION
    //////////////////////////////////////////////////////////////*/
    function setUp() public {
        deploy = new DeployScript();
        (vusd, _merc20) = deploy.run();

        vm.deal(spider, INITIAL_AMOUNT);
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
     * @dev to test the init() function
     * this function's moto is to set Token's name and symbol for the contract VUSD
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
        assertEq(aftermaxWithdrawalProcess, 100, "The initialization not passed");
        vm.stopPrank();
    }

    function testmintWithReserve() public _minit {
        //Arrange
        _merc20.mint(spider, 2e18);
        _merc20.approve(address(vusd), 2e18);
        //Act
        vusd.mintWithReserve(spider, INITIAL_AMOUNT);
        vusd.mintWithReserve(void, INITIAL_AMOUNT);
        console.log("VUSD balance of spider: ", vusd.balanceOf(spider));
        //Assert
        assertEq(vusd.balanceOf(void), INITIAL_AMOUNT);
        assertEq(vusd.balanceOf(spider), INITIAL_AMOUNT);
    }

    function testwithdraw() public _minit {
        //Arrange
        _merc20.mint(spider, INITIAL_AMOUNT);
        _merc20.approve(address(vusd), INITIAL_AMOUNT);
        //Act
        uint256 spiderBalance = _merc20.balanceOf(spider);
        console.log("Balance of spider: ", spiderBalance);
        vusd.mintWithReserve(spider, INITIAL_AMOUNT);
        vusd.withdraw(INITIAL_AMOUNT);
        console.log("Balance of spider: ", _merc20.balanceOf(spider));
        //Assert
        assertEq(_merc20.balanceOf(spider), 0, "Not burned");
    }

    function testprocessWithdrawals() public _minit {}

    function testgetDecimal() public {
        vusd.decimals();
    }
}
