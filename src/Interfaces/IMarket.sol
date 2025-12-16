// SPDX-License-Identifier: MIT
pragma solidity ^0.8.12;

interface IMarket {

    function factory() external view returns (address);
    function question() external view returns(bytes32);
    function collateralToken() external view returns (address);
    function admin() external view returns (address);
    function getOption(uint) external view returns (bytes32);
    function getUser(address) external view returns (uint);
    event BetPlaced(uint indexed optionId , address indexed user , uint amount);
    event OptionAdded(uint indexed optionId , bytes32 option);
    event AmountWithdraw(address indexed user, uint indexed optionId , uint amount);
    event WinnerAdded(uint indexed optionId );
}
