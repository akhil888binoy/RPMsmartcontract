// SPDX-License-Identifier: MIT
pragma solidity ^0.8.12;

import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";
import "@openzeppelin/contracts/security/ReentrancyGuard.sol";

contract Market  is IMarket{

    using SafeERC20 for IERC20;

    struct Bet{
        uint optionId;
        uint amount;
        bool claimed;
        bool exists;

    };

    struct Option{
        bytes32 option;
        bool winner;
        bool exists;
    };

    enum STATE{ OPEN , RESOLVED};
    address public immutable override factory;
    bytes32 public immutable override question;
    address public immutable override collateralToken;
    address public immutable override admin;
    STATE public state;
    mapping (uint => Option ) public options;
    mapping (address => Bet) public users;
    mapping (uint => uint ) public totalOptionsAmount;
    uint optionId = 0;
    uint public totalPool;

    constructor(){
        (factory , question , collateralToken , admin) = IMarketDeployer(msg.sender).parameters();
        state = STATE.OPEN;
    };
    modifier OnlyOpen {
        require(state == STATE.OPEN , "Market is not OPEN");
        _;
    };

    modifier OptionExist(uint optionId) {
        require(options[optionId].exists , "Option does not exist");
        _;
    };

    modifier UserAlreadyExist(address user){
        require(!users[user].exists , "User already exist" );
        _;
    };
    modifier OnlyAdmin {
        require (msg.sender == admin , "Only admin can call this function");
        _;
    };

    modifier OnlyNativeToken{
        require(collateralToken == address(0), "Only Native token ");
        _;
    };

    function addOptions(bytes32 option) external OnlyAdmin{
        require(!options[optionId].exists , "Option already  exist");
        options[optionId] = Option({
            option,
            false,
            true
        });
        emit OptionAdded(optionId , option);
        optionId++;
    };

    function placeBetERC20(uint optionId, uint amount ) external  OnlyOpen OptionExist(optionId) UserAlreadyExist(msg.sender){
        require( amount > 0 , "Amount must not be zero");
        Bet memory bet = Bet({
            optionId ,
            amount ,
            false ,
            true
        });
        users[msg.sender] = bet;
        totalPool += amount;
        totalOptionsAmount[optionId] += amount;
        IERC20(collateralToken).safeTransferFrom(msg.sender, address(this), amount);
        emit BetPlaced (optionId , msg.sender , amount );
    };

    function placeBetNative(uint optionId ) external  payable  OnlyNativeToken OnlyOpen OptionExist(optionId) UserAlreadyExist(msg.sender){
        require(msg.value > 0 , "Value must be greater than zero");
        Bet memory bet = Bet({
            optionId ,
            msg.value ,
            false,
            true
        });
        users[msg.sender] = bet;
        totalPool += msg.value;
        totalOptionsAmount[optionId] += msg.value;
        emit BetPlaced (optionId , msg.sender , msg.value );
    };

    function withdraw() external nonReentrant  {
        require(users[msg.sender].exists , "User doesnt exist" );
        require(state == STATE.RESOLVED, "Market is not Resolved");
        Bet storage  bet = users[msg.sender];
        require(!bet.claimed , "Already Claimed");
        bet.claimed = true;
        uint userOption = users[msg.sender].optionId;
        require(options[userOption].winner , "Your option is not winner");
        uint payoutPool = (totalPool * 95) / 100; // 5% fee
        uint user_payout = (bet.amount * payoutPool) / totalOptionsAmount[userOption];
        if (collateralToken == address(0)) {
            payable(msg.sender).transfer(user_payout);
        }else{
            IERC20(collateralToken).safeTransferFrom(address(this), msg.sender, user_payout);
        };
        emit AmountWithdraw(msg.sender , userOption , user_payout);
    };

    function addWinner(uint optionId) external OnlyAdmin OnlyOpen OptionExist(optionId){
        Option storage  option = options[optionId];
        option.winner = true;
        state = STATE.RESOLVED;
        emit WinnerAdded(optionId);
    };
}