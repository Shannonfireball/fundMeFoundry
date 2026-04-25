// SPDX-License-Identifier: MIT

pragma solidity ^0.8.18;

import { Test, console } from "forge-std/Test.sol";
import { FundMe } from "../../src/FundMe.sol";
import { DeployFundMe } from "../../script/DeployFundMe.s.sol";

contract FundMeTest is Test {
    FundMe fundMe;
    
    address USER = makeAddr("test-USER");
    uint256 constant AMOUNT = 0.1 ether;
    uint256 constant INITIAL_BALANCE = 10 ether;
    uint256 constant GAS_PRICE = 1;
    
    function setUp() external {
        // fundMe = new FundMe(0x694AA1769357215DE4FAC081bf1f309aDC325306);
        DeployFundMe deployFundMe = new DeployFundMe();
        fundMe = deployFundMe.run();
        vm.deal(USER, INITIAL_BALANCE);

    }

    function testMiniUsd() public {
        assertEq(fundMe.MINIMUM_USD_AMOUNT(), 5e18);
    }

    function testOwnerIsMsgSender () public {
        // console.log("address(this)",address(this));
        // console.log("msg.sender",msg.sender);
        // assertEq(fundMe.I_OWNER(), fundMe.sender);
        assertEq(fundMe.getOwner(), msg.sender);

    }

    function testPriceFeedVersionIsProper() public {
        // console.log("fundMe",fundMe);
        uint256 version = fundMe.getVersion();
        assertEq(version, 4);
    }

    function testFundFailsWithoutEnoughEth() public {
        vm.expectRevert();

        fundMe.fund();
    }

    function testFundUpdatesFundedDataStructure() public {    
        vm.prank(USER);// this sets the sender as USER

        fundMe.fund{ value: AMOUNT }();
        uint256 amountFunded = fundMe.getAddressToAmountFunded(USER);

        assertEq(amountFunded, AMOUNT);
    }


    function testFunderAddedToListOfFunders() public {    
        vm.prank(USER);// this sets the sender as USER

        fundMe.fund{ value: AMOUNT }();
        address funderAddress = fundMe.getFunder(0);
        
        assertEq(funderAddress, USER);
    }

    modifier funded() {
        vm.prank(USER);
        fundMe.fund{ value: AMOUNT }();
        _;
    }

    function testOnlyOwnerCanRemoveFunds() public funded {    
        vm.expectRevert();
        vm.prank(USER);
        fundMe.withdraw();
    }


    function testWithdrawAfterSingleFunder() public funded {    
        // arrange
        uint256 ownerFundsAmount = fundMe.getOwner().balance;
        uint256 contractFundsAmount = address(fundMe).balance;

        
        // act
        vm.prank(fundMe.getOwner());
        fundMe.withdraw();
        // assert
        uint256 endingOwnerFundsAmount = fundMe.getOwner().balance;
        uint256 endingContractFundsAmount = address(fundMe).balance;
        
        assertEq(endingContractFundsAmount, 0);
        assertEq(ownerFundsAmount + contractFundsAmount, endingOwnerFundsAmount);

    }



    function testWithdrawAfterFunders() public funded {    
        // arrange
        uint160 fundersCount = 10;
        uint160 startingFunderIndex = 1;

        for( uint160 i = startingFunderIndex; i < fundersCount; i++ ) {
            // cheatcode: sends amount and creats an account ( prank + deal )
            hoax(address(i), AMOUNT);
            fundMe.fund{ value: AMOUNT }();

        }


        uint256 ownerFundsAmount = fundMe.getOwner().balance;
        uint256 contractFundsAmount = address(fundMe).balance;


        // act
        uint256 gasStart = gasleft();// 1000
        vm.txGasPrice(GAS_PRICE);
   		vm.startPrank(fundMe.getOwner());
		fundMe.withdraw(); // cost: 200 used
		vm.stopPrank();
        uint256 gasEnd = gasleft();// 800
        uint256 gasUsed = ( gasStart - gasEnd ) * tx.gasprice; // tx.gasprice is buit in solidity, tesll you the current gas price

        // assert
        uint256 endingOwnerFundsAmount = fundMe.getOwner().balance;
        uint256 endingContractFundsAmount = address(fundMe).balance;
        
        assertEq(endingContractFundsAmount, 0);
        assert(ownerFundsAmount + contractFundsAmount == endingOwnerFundsAmount);

    }


    function testWithdrawAfterFundersCheaper() public funded {    
        // arrange
        uint160 fundersCount = 10;
        uint160 startingFunderIndex = 1;

        for( uint160 i = startingFunderIndex; i < fundersCount; i++ ) {
            // cheatcode: sends amount and creats an account ( prank + deal )
            hoax(address(i), AMOUNT);
            fundMe.fund{ value: AMOUNT }();

        }


        uint256 ownerFundsAmount = fundMe.getOwner().balance;
        uint256 contractFundsAmount = address(fundMe).balance;


        // act
        uint256 gasStart = gasleft();// 1000
        vm.txGasPrice(GAS_PRICE);
   		vm.startPrank(fundMe.getOwner());
		fundMe.cheapWithdraw(); // cost: 200 used
		vm.stopPrank();
        uint256 gasEnd = gasleft();// 800
        uint256 gasUsed = ( gasStart - gasEnd ) * tx.gasprice; // tx.gasprice is buit in solidity, tesll you the current gas price

        // assert
        uint256 endingOwnerFundsAmount = fundMe.getOwner().balance;
        uint256 endingContractFundsAmount = address(fundMe).balance;
        
        assertEq(endingContractFundsAmount, 0);
        assert(ownerFundsAmount + contractFundsAmount == endingOwnerFundsAmount);

    }
}