// SPDX-License-Identifier: MIT
pragma solidity ^0.8.12;

interface MarketDeployer{
    function parameters() external view returns(
        address factory,
        bytes32 question,
        uint endTime,
        address collateralToken,
        address admin,
    );
}