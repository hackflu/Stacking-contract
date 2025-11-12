// SPDX-License-Identifier: MIT

pragma solidity ^0.8.21;

import {Test} from "forge-std/Test.sol";
import {UpgradedStacking} from "../../src/UpgradedStacking.sol";
import {Vm} from "forge-std/Vm.sol";
import {ReceiveEth} from "../mock/mock.sol";

contract StackingTest is Test {
    UpgradedStacking upgradedStacking;
    ReceiveEth rejectContract;
    address public user = makeAddr("user");
    uint256 public userBalance = 1 ether;

    function setUp() external {
        upgradedStacking = new UpgradedStacking();
        rejectContract = new ReceiveEth();
    }

    //////////////////////////
    ///// stakeEth test /////
    /////////////////////////

    function testStakeEthWithNoEther() public {
        vm.startPrank(user);
        vm.expectRevert(UpgradedStacking.Stacking__InSufficientAmount.selector);
        upgradedStacking.StakeEth{value: 0}();
        vm.stopPrank();
    }

    function testStakeEth() public {
        vm.deal(user, userBalance);
        vm.startPrank(user);
        upgradedStacking.StakeEth{value: userBalance}();
        vm.stopPrank();
        assert(upgradedStacking.getContractBalance() == userBalance);
        assert(upgradedStacking.getUserDepositedBalance(user) == userBalance);
        assert(user.balance == 0);
    }

    modifier userDeposited() {
        vm.deal(user, userBalance);
        vm.prank(user);
        upgradedStacking.StakeEth{value: userBalance}();
        _;
    }

    function testEmitAfterStakeEth() public {
        vm.deal(user, userBalance);
        vm.recordLogs();
        vm.expectEmit(false, false, false, true, address(upgradedStacking));
        emit UpgradedStacking.StakingCompleted(true);
        vm.prank(user);
        upgradedStacking.StakeEth{value: userBalance}();
        Vm.Log[] memory recorded = vm.getRecordedLogs();
        assert(recorded.length > 0);
        assert(upgradedStacking.getContractBalance() == userBalance);
    }

    ///////////////////////////
    //// hasTimePassed test ///
    ///////////////////////////

    function testHasTimePassed() public {
        vm.warp(1641070800);
        bool val = upgradedStacking.hasTimePassed();
        assert(val == true);
    }

    //////////////////////////////
    ///// unstakeEth /////////////
    //////////////////////////////
    function testUnstakeEthWithZeroEth() public userDeposited {
        vm.startPrank(user);
        vm.expectRevert(UpgradedStacking.Stacking__AmountMustGtThanZero.selector);
        upgradedStacking.UnstakeEth(0);
        vm.stopPrank();
    }

    function testUnstakeOnMoreCollateral() public userDeposited {
        vm.expectRevert(UpgradedStacking.Stacking__CantPullThisMuchAmount.selector);
        upgradedStacking.UnstakeEth(userBalance + 2 ether);
    }

    function testUnstakeWithTimestamp() public userDeposited {
        vm.warp(block.timestamp + 20 days);
        vm.prank(user);
        vm.expectRevert(UpgradedStacking.Stacking__TimeDurationNotCompleted.selector);
        upgradedStacking.UnstakeEth(0.5 ether);
    }

    function testUnstakeEth() public userDeposited {
        vm.warp(block.timestamp + 21 days);
        vm.prank(user);
        upgradedStacking.UnstakeEth(0.5 ether);
        assert(upgradedStacking.getUserDepositedBalance(user) == 0.5 ether);
    }

    function testUnstakedCompletedEvent() public userDeposited {
        vm.warp(block.timestamp + 21 days);
        vm.expectEmit(true, false, false, true, address(upgradedStacking));
        emit UpgradedStacking.UnstakedCompleted(user, 0.5 ether);
        vm.prank(user);
        upgradedStacking.UnstakeEth(0.5 ether);
    }

    /////////////////////////////////
    //////// unstacking failed /////
    ////////////////////////////////
    function testUnstakingFailedError() public userDeposited {
        vm.deal(address(rejectContract), 1 ether);
        vm.prank(address(rejectContract));
        upgradedStacking.StakeEth{value: 1 ether}();

        // Time aage badhao
        vm.warp(block.timestamp + 21 days);

        // Unstake karne ki koshish - FAIL HOGA ✅
        vm.prank(address(rejectContract));
        vm.expectRevert(UpgradedStacking.Stacking__UnstakingFailed.selector);
        upgradedStacking.UnstakeEth(0.5 ether);
    }

    /////////////////////////////////
    ///// fallabck event ///////////
    ///////////////////////////////
    function testFallbackEmitsEvent() public {
        uint256 amount = 1 ether;
        bytes memory data = abi.encodeWithSignature("unKnownFunction(uint256)", 123);
        vm.deal(user, 1 ether);
        vm.prank(user);
        vm.expectEmit(true, false, false, true, address(upgradedStacking));
        emit UpgradedStacking.FallBackCalled(user, amount, data);
        (bool success,) = address(upgradedStacking).call{value: amount}(data);
        assertTrue(success);
    }

    ////////////////////////////////////
    ////// revert func test ///////////
    //////////////////////////////////
    function testRevert() public {
        vm.deal(user, 1 ether);
        vm.prank(user);
        vm.expectEmit(false, false, false, true, address(upgradedStacking));
        emit UpgradedStacking.Log("receive function working");
        (bool success,) = address(upgradedStacking).call{value: 1 ether}("");
        assertTrue(success);
    }

    ////////////////////////////
    /////// calulateReward ////
    ///////////////////////////
    function testCalculateRewardAfter21Days() public {
        vm.prank(user);
        vm.deal(user, 5 ether);
        upgradedStacking.StakeEth{value: 5 ether}();

        vm.warp(block.timestamp + 21 days);
        uint256 rewardRate = 1e16;
        uint256 stakedAmount = 5 ether;
        uint256 duration = 21 days;
        uint256 expectedReward = (stakedAmount * rewardRate * duration) / (1 days * 1e18);

        uint256 actualReward = upgradedStacking.calculateReward(user);
        assertApproxEqAbs(actualReward, expectedReward, 1e12); // small tolerance
    }

    function testClaimRewardSuccess() public {
        vm.prank(user);
        vm.deal(user, 5 ether);
        upgradedStacking.StakeEth{value: 5 ether}();
        vm.warp(block.timestamp + 10 days);

        uint256 rewardBefore = upgradedStacking.calculateReward(user);
        uint256 balanceBefore = user.balance;
        vm.prank(user);
        upgradedStacking.claimReward();

        uint256 balanceAfter = user.balance;

        assertGt(balanceAfter, balanceBefore, "User balance should increase after claiming reward");
        assertApproxEqAbs(balanceAfter - balanceBefore, rewardBefore, 1e9);
    }

    function testClaimRewardRevertsIfNoStake() public {
        vm.expectRevert(UpgradedStacking.Stacking__InSufficientAmount.selector);
        vm.prank(user);
        upgradedStacking.claimReward();
    }

    function testClaimRewardRevertsIfZeroReward() public {
        vm.prank(user);
        vm.expectRevert(UpgradedStacking.Stacking__InSufficientAmount.selector);
        upgradedStacking.claimReward();
    }
}
