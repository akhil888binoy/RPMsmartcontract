// SPDX-License-Identifier: MIT
pragma solidity ^0.8.12;

import "../Interfaces/IMarketFactory.sol";
import "../MarketDeployer/MarketDeployer.sol";

contract MarketFactory is IMarketFactory , MarketDeployer{
    
    mapping (bytes32 => address) public override getMarket;
    function createMarket(
        bytes32 question,
        address collateralToken,
    ) external override returns (address market){
        market = deploy(address(this), question  , collateralToken , msg.sender);
        bytes32 key = keccak256(abi.encode(address(this), question  , collateralToken , msg.sender));
        getMarket[key] = market;
        emit MarketCreated(question , market  , collateralToken , msg.sender);
    }
}