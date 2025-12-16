
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.12;

interface IMarketFactory{
    event MarketCreated(bytes32 indexed question, address market, uint endTime, address collateralToken, address indexed admin);

    function getMarket(
        bytes32 key
    ) external view returns (address market);

    function createMarket(
        bytes32 question,
        uint endTime,
        address collateralToken,
        address admin
    ) external view returns (address market);

    
}