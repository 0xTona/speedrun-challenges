// SPDX-License-Identifier: MIT
pragma solidity 0.8.20; //Do not change the solidity version as it negatively impacts submission grading

import "@openzeppelin/contracts/token/ERC20/IERC20.sol";

contract DEX {
    /////////////////
    /// Errors //////
    /////////////////

    error DexAlreadyInitialized();
    error InvalidEthAmount();
    error InvalidTokenAmount();
    error InsufficientLiquidity(uint256 available, uint256 required);

    //////////////////////
    /// State Variables //
    //////////////////////

    IERC20 public immutable token;
    uint256 public totalLiquidity;
    mapping(address => uint256) public liquidity;

    ////////////////
    /// Events /////
    ////////////////

    event EthToTokenSwap(address swapper, uint256 tokenOutput, uint256 ethInput);
    event TokenToEthSwap(address swapper, uint256 tokenInput, uint256 ethOutput);
    event LiquidityProvided(address provider, uint256 liquidityMinted, uint256 ethDeposited, uint256 tokensDeposited);
    event LiquidityRemoved(address provider, uint256 liquidityRemoved, uint256 ethWithdrawn, uint256 tokensWithdrawn);

    ///////////////////
    /// Constructor ///
    ///////////////////

    constructor(address tokenAddr) {
        token = IERC20(tokenAddr);
    }

    ///////////////////
    /// Functions /////
    ///////////////////

    function init(uint256 tokens) public payable returns (uint256 initialLiquidity) {
        if (totalLiquidity != 0) revert DexAlreadyInitialized();
        if (msg.value == 0) revert InvalidEthAmount();
        require(token.transferFrom(msg.sender, address(this), tokens), "Token transfer failed");
        initialLiquidity = msg.value;
        liquidity[msg.sender] = initialLiquidity;
        totalLiquidity = initialLiquidity;
        emit LiquidityProvided(msg.sender, initialLiquidity, msg.value, tokens);
    }

    function price(uint256 xInput, uint256 xReserves, uint256 yReserves) public pure returns (uint256 yOutput) {
        if (xInput == 0) return 0;
        return (yReserves * xInput * 997) / (xReserves * 1000 + xInput * 997);
    }

    function getLiquidity(address lp) public view returns (uint256 lpLiquidity) {
        return liquidity[lp];
    }

    function ethToToken() public payable returns (uint256 tokenOutput) {
        if (msg.value == 0) revert InvalidEthAmount();
        uint256 ethReserve = address(this).balance - msg.value;
        tokenOutput = price(msg.value, ethReserve, token.balanceOf(address(this)));
        require(token.transfer(msg.sender, tokenOutput), "Token transfer failed");
        emit EthToTokenSwap(msg.sender, tokenOutput, msg.value);
    }

    function tokenToEth(uint256 tokenInput) public returns (uint256 ethOutput) {
        if (tokenInput == 0) revert InvalidTokenAmount();
        uint256 tokenReserve = token.balanceOf(address(this));
        ethOutput = price(tokenInput, tokenReserve, address(this).balance);
        require(token.transferFrom(msg.sender, address(this), tokenInput), "Token transfer failed");
        (bool sent,) = msg.sender.call{value: ethOutput}("");
        require(sent, "ETH transfer failed");
        emit TokenToEthSwap(msg.sender, tokenInput, ethOutput);
    }

    function deposit() public payable returns (uint256 tokensDeposited) {
        if (msg.value == 0) revert InvalidEthAmount();
        uint256 ethReserve = address(this).balance - msg.value;
        tokensDeposited = (msg.value * token.balanceOf(address(this))) / ethReserve + 1;
        uint256 liquidityMinted = (msg.value * totalLiquidity) / ethReserve;
        require(token.transferFrom(msg.sender, address(this), tokensDeposited), "Token transfer failed");
        liquidity[msg.sender] += liquidityMinted;
        totalLiquidity += liquidityMinted;
        emit LiquidityProvided(msg.sender, liquidityMinted, msg.value, tokensDeposited);
    }

    function withdraw(uint256 amount) public returns (uint256 ethAmount, uint256 tokenAmount) {
        uint256 userLiquidity = liquidity[msg.sender];
        if (amount > userLiquidity) revert InsufficientLiquidity(userLiquidity, amount);
        if (amount == 0) revert InsufficientLiquidity(userLiquidity, amount);
        ethAmount = (amount * address(this).balance) / totalLiquidity;
        tokenAmount = (amount * token.balanceOf(address(this))) / totalLiquidity;
        liquidity[msg.sender] = userLiquidity - amount;
        totalLiquidity -= amount;
        require(token.transfer(msg.sender, tokenAmount), "Token transfer failed");
        (bool sent,) = msg.sender.call{value: ethAmount}("");
        require(sent, "ETH transfer failed");
        emit LiquidityRemoved(msg.sender, amount, ethAmount, tokenAmount);
    }
}
