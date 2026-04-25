// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;


import { Script, console } from "forge-std/Script.sol";
import { DevOpsTools } from "../lib/foundry-devops/src/DevOpsTools.sol";
import { FundMe } from "../src/FundMe.sol";

contract FundFundMe is Script {
    uint256 constant AMOUNT = 0.01 ether;

    function fundFundMe( address mostRecentDeployed) public {
        vm.startBroadcast();
        FundMe(payable(mostRecentDeployed)).fund{ value: AMOUNT }();
        vm.stopBroadcast();
        console.log("funded fundMe with %s", AMOUNT);
    }

    function run() external {
        address mostRecentDeployedContract = DevOpsTools.get_most_recent_deployment("FundMe", block.chainid );
        fundFundMe(mostRecentDeployedContract);
    }
}

contract WithdrawFundMe is Script {

    function withdrawFundMe( address mostRecentDeployed) public {
        vm.startBroadcast();
        FundMe(payable(mostRecentDeployed)).withdraw();
        vm.stopBroadcast();
        console.log("funds removed");
    }

    function run() external {
        address mostRecentDeployedContract = DevOpsTools.get_most_recent_deployment("FundMe", block.chainid );
        withdrawFundMe(mostRecentDeployedContract);
    }
}

