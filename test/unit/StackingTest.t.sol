// SPDX-License-Identifier: MIT

pragma solidity ^0.8.21;

import {Test} from "forge-std/Test.sol";
import {Stacking} from "../../src/Stacking.sol";
import {Vm} from "forge-std/Vm.sol";
import {ReceiveEth} from "../mock/mock.sol";

contract StackingTest is Test {
    Stacking stacking;
    ReceiveEth rejectContract;
    address public user = makeAddr("user");
    uint256 public userBalance = 1 ether;

    function setUp() external {
        stacking = new Stacking();
        rejectContract = new ReceiveEth();
    }

    //////////////////////////
    ///// stakeEth test /////
    /////////////////////////

    function testStakeEthWithNoEther() public {
        vm.startPrank(user);
        vm.expectRevert(Stacking.Stacking__InSufficientAmount.selector);
        stacking.StakeEth{value: 0}();
        vm.stopPrank();
    }

    function testStakeEth() public {
        vm.deal(user, userBalance);
        vm.startPrank(user);
        stacking.StakeEth{value: userBalance}();
        vm.stopPrank();
        assert(stacking.getContractBalance() == userBalance);
        assert(stacking.getUserDepositedBalance(user) == userBalance);
        assert(user.balance == 0);
    }

    modifier userDeposited() {
        vm.deal(user, userBalance);
        vm.prank(user);
        stacking.StakeEth{value: userBalance}();
        _;
    }

    function testEmitAfterStakeEth() public {
        vm.deal(user, userBalance);
        vm.recordLogs();
        vm.expectEmit(false, false, false, true, address(stacking));
        emit Stacking.StakingCompleted(true);
        vm.prank(user);
        stacking.StakeEth{value: userBalance}();
        Vm.Log[] memory recorded = vm.getRecordedLogs();
        assert(recorded.length > 0);
        assert(stacking.getContractBalance() == userBalance);
    }

    ///////////////////////////
    //// hasTimePassed test ///
    ///////////////////////////

    function testHasTimePassed() public {
        vm.warp(1641070800);
        bool val = stacking.hasTimePassed();
        assert(val == true);
    }

    //////////////////////////////
    ///// unstakeEth /////////////
    //////////////////////////////
    function testUnstakeEthWithZeroEth() public userDeposited {
        vm.startPrank(user);
        vm.expectRevert(Stacking.Stacking__AmountMustGtThanZero.selector);
        stacking.UnstakeEth(0);
        vm.stopPrank();
    }

    function testUnstakeOnMoreCollateral() public userDeposited {
        vm.expectRevert(Stacking.Stacking__CantPullThisMuchAmount.selector);
        stacking.UnstakeEth(userBalance + 2 ether);
    }

    function testUnstakeWithTimestamp() public userDeposited {
        vm.warp(block.timestamp + 20 days);
        vm.prank(user);
        vm.expectRevert(Stacking.Stacking__TimeDurationNotCompleted.selector);
        stacking.UnstakeEth(0.5 ether);
    }

    function testUnstakeEth() public userDeposited {
        vm.warp(block.timestamp + 21 days);
        vm.prank(user);
        stacking.UnstakeEth(0.5 ether);
        assert(stacking.getUserDepositedBalance(user) == 0.5 ether);
    }

    function testUnstakedCompletedEvent() public userDeposited {
        vm.warp(block.timestamp + 21 days);
        vm.expectEmit(true, false, false, true, address(stacking));
        emit Stacking.UnstakedCompleted(user, 0.5 ether);
        vm.prank(user);
        stacking.UnstakeEth(0.5 ether);
    }
    /////////////////////////////////
    //////// unstacking failed /////
    ////////////////////////////////

    function testUnstakingFailedError() public userDeposited {
        vm.deal(address(rejectContract), 1 ether);
        vm.prank(address(rejectContract));
        stacking.StakeEth{value: 1 ether}();

        // Time aage badhao
        vm.warp(block.timestamp + 21 days);

        // Unstake karne ki koshish - FAIL HOGA ✅
        vm.prank(address(rejectContract));
        vm.expectRevert(Stacking.Stacking__UnstakingFailed.selector);
        stacking.UnstakeEth(0.5 ether);
    }

    /////////////////////////////////
    ///// fallabck event ///////////
    ///////////////////////////////
    function testFallbackEmitsEvent() public {
        uint256 amount = 1 ether;
        bytes memory data = abi.encodeWithSignature("unKnownFunction(uint256)", 123);
        vm.deal(user, 1 ether);
        vm.prank(user);
        vm.expectEmit(true, false, false, true, address(stacking));
        emit Stacking.FallBackCalled(user, amount, data);
        (bool success,) = address(stacking).call{value: amount}(data);
        assertTrue(success);
    }

    ////////////////////////////////////
    ////// revert func test ///////////
    //////////////////////////////////
    function testRevert() public {
        vm.deal(user, 1 ether);
        vm.prank(user);
        vm.expectEmit(false, false, false, true, address(stacking));
        emit Stacking.Log("receive function working");
        (bool success,) = address(stacking).call{value: 1 ether}("");
        assertTrue(success);
    }
}
