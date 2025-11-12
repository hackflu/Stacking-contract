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

import {UUPSUpgradeable} from "@openzeppelin/contracts-upgradeable/proxy/utils/UUPSUpgradeable.sol";
import {Initializable} from "@openzeppelin/contracts-upgradeable/proxy/utils/Initializable.sol";
import {OwnableUpgradeable} from "@openzeppelin/contracts-upgradeable/access/OwnableUpgradeable.sol";

/**
 * @title Stacking contract
 * @author Devilknowyou
 * @notice creating this contract to learn the Upgradebility
 */
contract Stacking is Initializable, UUPSUpgradeable, OwnableUpgradeable {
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

    function initalize() public initializer {
        s_whenItStacked = block.timestamp;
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

    function getContractBalance() public view returns (uint256) {
        return address(this).balance;
    }

    function getUserDepositedBalance(address _user) public view returns (uint256) {
        return s_blance[_user];
    }

    function version() external pure returns (uint256) {
        return 1;
    }

    function _authorizeUpgrade(address newImplementation) internal override {}
}
