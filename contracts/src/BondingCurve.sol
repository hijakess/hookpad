// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

import "./HookPadToken.sol";
import "./interfaces/IHookPadFeeSplitter.sol";

/// @title BondingCurve
/// @notice Constant-product bonding curve for HookPad launches
/// @dev Sells tokens at increasing price until $25K MCap threshold
contract BondingCurve {
    // --- Constants ---
    uint256 public constant TOTAL_SUPPLY = 5000 ether;       // 5,000 tokens (18 decimals)
    uint256 public constant CURVE_ALLOCATION = 4000 ether;   // 4,000 for curve (80%)
    uint256 public constant LP_RESERVE = 1000 ether;         // 1,000 for LP (20%)
    uint256 public constant BONDING_MCAP = 25000 ether;      // $25,000 bonding threshold
    uint256 public constant FEE_BPS = 100;                    // 1% fee on trades

    // --- State ---
    HookPadToken public token;
    address public treasury;
    bool public bonded;

    uint256 public virtualEth;
    uint256 public virtualTokens;

    // --- Events ---
    event Buy(address indexed buyer, uint256 ethIn, uint256 tokensOut, uint256 price);
    event Sell(address indexed seller, uint256 tokensIn, uint256 ethOut, uint256 price);
    event Bonded(uint256 mcap, uint256 ethForLP, uint256 tokensForLP);

    constructor(address treasury_) {
        require(treasury_ != address(0), "Invalid treasury");
        treasury = treasury_;

        // Deploy token - all supply goes to this curve
        token = new HookPadToken("HookPad Token", "TEST", address(this), TOTAL_SUPPLY);

        // Initialize virtual reserves for constant product
        // Starting price ~$0.50 at 5000 virtual tokens
        virtualEth = 10 ether;
        virtualTokens = 5000 ether;
    }

    // --- Price ---

    function getCurrentPrice() public view returns (uint256) {
        if (virtualTokens == 0) return type(uint256).max;
        return (virtualEth * 1 ether) / virtualTokens;
    }

    function getCurrentMCap() public view returns (uint256) {
        return getCurrentPrice() * TOTAL_SUPPLY / 1 ether;
    }

    function getEthForTokens(uint256 tokenAmount) public view returns (uint256) {
        uint256 newVirtualTokens = virtualTokens + tokenAmount;
        uint256 newVirtualEth = (virtualEth * virtualTokens) / newVirtualTokens;
        return virtualEth - newVirtualEth;
    }

    function getTokensForEth(uint256 ethAmount) public view returns (uint256) {
        uint256 feeEth = (ethAmount * FEE_BPS) / 10000;
        uint256 netEth = ethAmount - feeEth;
        uint256 newVirtualEth = virtualEth + netEth;
        uint256 newVirtualTokens = (virtualEth * virtualTokens) / newVirtualEth;
        return virtualTokens - newVirtualTokens;
    }

    // --- Buy ---

    function buy() public payable {
        require(!bonded, "Already bonded");
        require(msg.value > 0, "Zero ETH");

        uint256 fee = (msg.value * FEE_BPS) / 10000;
        uint256 netEth = msg.value - fee;
        uint256 tokensOut = getTokensForEth(msg.value);
        require(tokensOut > 0, "Insufficient output");
        require(token.balanceOf(address(this)) >= tokensOut, "Not enough tokens");

        // Update virtual reserves
        virtualEth += netEth;
        virtualTokens -= tokensOut;

        // Transfer tokens to buyer
        token.transfer(msg.sender, tokensOut);

        // Send fee to treasury
        if (fee > 0) {
            (bool sent,) = treasury.call{value: fee}("");
            require(sent, "Fee transfer failed");
        }

        emit Buy(msg.sender, msg.value, tokensOut, getCurrentPrice());

        // Check bonding condition
        if (getCurrentMCap() >= BONDING_MCAP) {
            _bond();
        }
    }

    // --- Sell ---

    function sell(uint256 tokenAmount) external {
        require(!bonded, "Already bonded");
        require(tokenAmount > 0, "Zero tokens");
        require(token.balanceOf(msg.sender) >= tokenAmount, "Insufficient balance");

        uint256 ethOut = getEthForTokens(tokenAmount);
        uint256 fee = (ethOut * FEE_BPS) / 10000;
        uint256 netEth = ethOut - fee;

        require(netEth > 0, "Insufficient output");

        // Update virtual reserves
        virtualTokens += tokenAmount;
        virtualEth -= netEth;

        // Transfer tokens from seller
        token.transferFrom(msg.sender, address(this), tokenAmount);

        // Send ETH to seller
        (bool sent,) = msg.sender.call{value: netEth}("");
        require(sent, "ETH transfer failed");

        // Send fee to treasury
        if (fee > 0) {
            (bool feeSent,) = treasury.call{value: fee}("");
            require(feeSent, "Fee transfer failed");
        }

        emit Sell(msg.sender, tokenAmount, netEth, getCurrentPrice());
    }

    // --- Bonding ---

    function _bond() internal {
        bonded = true;
        uint256 ethForLP = address(this).balance;

        token.markBondingComplete();

        // Burn curve tokens that weren't sold
        uint256 unsold = token.balanceOf(address(this)) - LP_RESERVE;
        if (unsold > 0) {
            token.transfer(address(0xdead), unsold);
        }

        emit Bonded(getCurrentMCap(), ethForLP, LP_RESERVE);
    }

    // --- Fallback ---

    receive() external payable {
        buy();
    }
}
