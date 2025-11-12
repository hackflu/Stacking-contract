// SPDX-License-Identifier: MIT

// Layout of the contract file:
// version
// imports
// interfaces, libraries, contract
// errors

// Inside Contract:
// Type declarations
// State variables
// Events
// Modifiers
// Functions

// Layout of Functions:
// constructor
// receive function (if exists)
// fallback function (if exists)
// external
// public
// internal
// private
// view & pure functions

pragma solidity ^0.8.21;

import {Initializable} from "@openzeppelin/contracts-upgradeable/proxy/utils/Initializable.sol";
import {UUPSUpgradeable} from "@openzeppelin/contracts-upgradeable/proxy/utils/UUPSUpgradeable.sol";

/**
 * @title Stacking contract
 * @author Devilknowyou
 * @notice creating this contract to learn the Upgradebility
 */
contract UpgradedStacking is Initializable, UUPSUpgradeable {
    ////////////////////
    //// errors ///////
    //////////////////
    error Stacking__InSufficientAmount();
    error Stacking__CantPullThisMuchAmount();
    error Stacking__UnstakingFailed();
    error Stacking__TimeDurationNotCompleted();
    error Stacking__AmountMustGtThanZero();
    ///////////////////////////////////
    //////// State variables //////////
    ///////////////////////////////////

    mapping(address => uint256) private s_blance;
    uint256 public s_whenItStacked;
    //////////////////////////
    /////// event ///////////
    ////////////////////////

    event StakingCompleted(bool);
    event UnstakedCompleted(address indexed user, uint256 amount);
    event FallBackCalled(address indexed sender, uint256 amount, bytes);
    event Log(string message);

    /////////////////////////
    //// constructor ////////
    ////////////////////////
    constructor() {
        _disableInitializers();
    }

    receive() external payable {
        emit Log("receive function working");
    }

    fallback() external payable {
        emit FallBackCalled(msg.sender, msg.value, msg.data);
    }

    /////////////////////////
    //////// function //////
    ///////////////////////
    function StakeEth() public payable {
        if (msg.value == 0 ether) {
            revert Stacking__InSufficientAmount();
        }
        s_blance[msg.sender] += msg.value;
        emit StakingCompleted(true);
    }

    function hasTimePassed() public view returns (bool) {
        uint256 currentTimePassed = block.timestamp;
        return currentTimePassed >= s_whenItStacked + 21 days;
    }

    function UnstakeEth(uint256 _amount) public {
        if (_amount == 0) {
            revert Stacking__AmountMustGtThanZero();
        }
        if (s_blance[msg.sender] < _amount) {
            revert Stacking__CantPullThisMuchAmount();
        }
        if (!hasTimePassed()) {
            revert Stacking__TimeDurationNotCompleted();
        }
        s_blance[msg.sender] -= _amount;
        (bool success,) = msg.sender.call{value: _amount}("");
        if (!success) {
            revert Stacking__UnstakingFailed();
        }
        emit UnstakedCompleted(msg.sender, _amount);
    }

    function calculateReward(address _user) public view returns (uint256) {
        uint256 stakedAmount = s_blance[_user];
        if (stakedAmount == 0) return 0;

        uint256 stakingDuration = block.timestamp - s_whenItStacked;
        uint256 rewardRate = 1e16; // e.g. 1% per day (0.01 * 1e18)
        uint256 reward = (stakedAmount * rewardRate * stakingDuration) / (1 days * 1e18);
        return reward;
    }

    function claimReward() public {
        uint256 reward = calculateReward(msg.sender);
        if (reward == 0) revert Stacking__InSufficientAmount();

        (bool success,) = msg.sender.call{value: reward}("");
        if (!success) revert Stacking__UnstakingFailed();

        emit Log("Reward claimed successfully");
    }

    function getContractBalance() public view returns (uint256) {
        return address(this).balance;
    }

    function getUserDepositedBalance(address _user) public view returns (uint256) {
        return s_blance[_user];
    }

    function version() external pure returns (uint256) {
        return 2;
    }

    function _authorizeUpgrade(address newImplementation) internal override {}
}
