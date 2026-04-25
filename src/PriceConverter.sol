// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

import {AggregatorV3Interface} from "@chainlink/contracts/src/v0.8/shared/interfaces/AggregatorV3Interface.sol";

library PriceConverter {

    function getEthPrice( AggregatorV3Interface feed ) internal view returns(uint256) {
        // AggregatorV3Interface feed = AggregatorV3Interface(0x694AA1769357215DE4FAC081bf1f309aDC325306);
        ( , int256 answer, , , ) = feed.latestRoundData();
        return uint256( answer * 1e10 );
    }

    function getConversionRate( uint256 ethAmount, AggregatorV3Interface feed ) internal view returns(uint256) {
        uint256 ethPrice = getEthPrice(feed);
        uint256 ethAmountUsd = ( ethPrice * ethAmount )  / 1e18;
        return ethAmountUsd;
    }
}
