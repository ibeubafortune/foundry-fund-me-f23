// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test} from "forge-std/Test.sol";
import {FundMe} from "../../src/FundMe.sol";
import {DeployFundMe} from "../../script/DeployFundMe.s.sol";
import {FundFundMe, WithdrawFundMe} from "../../script/Interactions.s.sol";

contract InteractionsTest is Test {
    FundMe fundMe;

  address USER = makeAddr("user");
  uint256 constant SEND_AMOUNT = 0.1 ether;
  uint256 constant STARTING_BALANCE = 10 ether;

  function setUp() external {
      DeployFundMe deployFundMe = new DeployFundMe();
      fundMe = deployFundMe.run();
      vm.deal(USER, STARTING_BALANCE);
  }
  function testUserCanFund() public {
       FundFundMe funder = new FundFundMe();
       vm.deal(address(funder), 1e18);
       funder.fundFundMe(address(fundMe));  


              WithdrawFundMe withdrawFundMe = new WithdrawFundMe();
       withdrawFundMe.withdrawFundMe(address(fundMe));
       assert(address(fundMe).balance == 0);
    
    }

   
}