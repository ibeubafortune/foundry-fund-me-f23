// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test} from "forge-std/Test.sol";
import {FundMe} from "../../src/FundMe.sol";
import {DeployFundMe} from "../../script/DeployFundMe.s.sol";

contract FundMeTest is Test {
   FundMe fundMe;

  address USER = makeAddr("user");
  uint256 constant SEND_AMOUNT = 0.1 ether;
  uint256 constant STARTING_BALANCE = 10 ether;

  function setUp() external {
      DeployFundMe deployFundMe = new DeployFundMe();
      fundMe = deployFundMe.run();
      vm.deal(USER, STARTING_BALANCE);
  }

  function testDemo() public view {
    assertEq(fundMe.MINIMUM_USD(), 5e18);
  }

  function testOwnerIsMsgSender() public view {
    assertEq(fundMe.getOwner(), msg.sender);
  }
  
function testPriceFeedVersionIsAccurate() public view{
    uint256 version = fundMe.getVersion();
    assertTrue(version >= 4);
  }

function testFundFailsWithoutEnoughETH() public {
  vm.expectRevert();
  fundMe.fund(); // 0.01 ETH
}

function testFundUpdatesFundedDataStructure() public {
  vm.prank(USER);

  fundMe.fund{value: SEND_AMOUNT}();
  uint256 amountFunded = fundMe.getAddressToAmountFunded(USER);
  assertEq(amountFunded, SEND_AMOUNT);
}

function testAddsFunderToArrayOfFunders() public {
  vm.prank(USER);
  fundMe.fund{value: SEND_AMOUNT}();

  address funder = fundMe.getFunder(0);
  assertEq(funder, USER);
}

modifier funded(){
  vm.prank(USER);
  fundMe.fund{value: SEND_AMOUNT}();
  _;
}

function testOnlyOwnerCanWithdraw() public funded{
  vm.prank(USER);
  vm.expectRevert();
  fundMe.withdraw();
}

function testWithdrawWithASingleFunder() public funded {
  // Arrange
  uint256 startingOwnerBalance = fundMe.getOwner().balance;
  uint256 startingFundMeBalance = address(fundMe).balance;

  // Act
  vm.prank(fundMe.getOwner());
  fundMe.withdraw();

  // Assert
  uint256 endingOwnerBalance = fundMe.getOwner().balance;
  uint256 endingFundMeBalance = address(fundMe).balance;
  assertEq(endingFundMeBalance, 0);
  assertEq(startingOwnerBalance + startingFundMeBalance, endingOwnerBalance);
}

function testWithdrawFromMultpleFundersCheaper() public funded {
  // Arrange
  uint160 numberOfFunders = 10;
  uint160 startingFunderIndex = 1;

  for (uint160 i=startingFunderIndex; i < numberOfFunders; i++){
    hoax(address(i), SEND_AMOUNT);
    fundMe.fund{value: SEND_AMOUNT}();
  }

  uint256 startOwnerBalance = fundMe.getOwner().balance;
  uint256 startFundMeBalance = address(fundMe).balance;

  // Act
  vm.startPrank(fundMe.getOwner());
  fundMe.cheaperWithdraw();
  vm.stopPrank();

  // Assert
  assert(address(fundMe).balance == 0);
  assert(startOwnerBalance + startFundMeBalance == fundMe.getOwner().balance);
}
function testWithdrawFromMultpleFunders() public funded {
  // Arrange
  uint160 numberOfFunders = 10;
  uint160 startingFunderIndex = 1;

  for (uint160 i=startingFunderIndex; i < numberOfFunders; i++){
    hoax(address(i), SEND_AMOUNT);
    fundMe.fund{value: SEND_AMOUNT}();
  }

  uint256 startOwnerBalance = fundMe.getOwner().balance;
  uint256 startFundMeBalance = address(fundMe).balance;

  // Act
  vm.startPrank(fundMe.getOwner());
  fundMe.withdraw();
  vm.stopPrank();

  // Assert
  assert(address(fundMe).balance == 0);
  assert(startOwnerBalance + startFundMeBalance == fundMe.getOwner().balance);
}
}


