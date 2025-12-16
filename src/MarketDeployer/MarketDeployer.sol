
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.12;


import "../Market/Market.sol";
import "../Interfaces/IMarketDeployer.sol";

contract MarketDeployer is IMarketDeployer{ 

    struct Parameters{
        address factory;
        bytes32 question;
        address collateralToken;
        address admin;
    }

    Parameters public override parameters;
    
    function deploy(
        address factory,
        bytes32 question,
        address collateralToken,
        address admin
    ) internal returns (address market){
        parameters = Parameters({
            factory: factory,
            question:question,
            collateralToken:collateralToken,
            admin:admin
        });
        market = address(new Market{salt:keccak256(abi.encode(
            factory,
            question,
            collateralToken,
            admin
        ))}());
        delete parameters;
    }
}