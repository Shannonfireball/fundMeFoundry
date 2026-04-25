// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

import {PriceConverter} from "./PriceConverter.sol";
import {AggregatorV3Interface} from "@chainlink/contracts/src/v0.8/shared/interfaces/AggregatorV3Interface.sol";

error FundMe__NotOwner();

contract FundMe {

    address private immutable I_OWNER;
    AggregatorV3Interface private s_priceFeed;
    constructor( address feedAddress ) {
        I_OWNER = msg.sender;
        s_priceFeed = AggregatorV3Interface(feedAddress); // 0x694AA1769357215DE4FAC081bf1f309aDC325306
    }


    using PriceConverter for uint256;

    address[] s_funders;

    mapping ( address funder => uint256 amount ) private s_addressToAmountFunded;

    uint256 public constant MINIMUM_USD_AMOUNT  = 5e18;

    function fund() public payable {

        require(msg.value.getConversionRate(s_priceFeed) >= MINIMUM_USD_AMOUNT, "You need to send atleat five dollars");

        s_funders.push(msg.sender);
        s_addressToAmountFunded[msg.sender] += msg.value;
    }


    function cheapWithdraw() public onlyOwner {
        uint256 fundersLength = s_funders.length;
        
        for(uint256 funderIndex; funderIndex < fundersLength; funderIndex++ ) {
            address funder = s_funders[funderIndex];
            s_addressToAmountFunded[funder] = 0;

        }
        //                  length
        s_funders = new address[](0);

        ( bool callSuccess, ) = payable(msg.sender).call{value: address(this).balance}("");
        require(callSuccess, "transaction failed");
    }


    function withdraw() public onlyOwner {

        for(uint256 funderIndex; funderIndex < s_funders.length; funderIndex++ ) {
            address funder = s_funders[funderIndex];
            s_addressToAmountFunded[funder] = 0;

        }
        //                  length
        s_funders = new address[](0);

        ( bool callSuccess, ) = payable(msg.sender).call{value: address(this).balance}("");
        require(callSuccess, "transaction failed");
    }


    function getVersion() public view returns(uint256) {
        // AggregatorV3Interface s_priceFeed = AggregatorV3Interface(0x694AA1769357215DE4FAC081bf1f309aDC325306);
        return s_priceFeed.version();
    }

    modifier onlyOwner(){
        // require(msg.sender == I_OWNER, "Must Be Owner!");
        if(msg.sender != I_OWNER) {
            revert FundMe__NotOwner();
        }
        
        _;
    }


    receive() external payable {
        fund();
    }

    fallback() external payable {
        fund();
    }


    // getters
    function getAddressToAmountFunded( address checkAddress ) external view returns(uint256) {
        return s_addressToAmountFunded[checkAddress];
    }

    function getFunder( uint256 index ) external view returns(address) {
        return s_funders[index];
    }

    function getOwner() external view returns(address) {
        return I_OWNER;
    }
}