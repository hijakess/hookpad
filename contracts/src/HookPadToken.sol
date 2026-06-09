// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

import "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

/// @title HookPadToken
/// @notice ERC-20 token deployed by HookPad launchpad
contract HookPadToken is ERC20, Ownable {
    bool public bondingComplete;

    constructor(
        string memory name_,
        string memory symbol_,
        address bondingCurve_,
        uint256 totalSupply_
    ) ERC20(name_, symbol_) Ownable(bondingCurve_) {
        _mint(bondingCurve_, totalSupply_);
    }

    function markBondingComplete() external onlyOwner {
        bondingComplete = true;
    }
}
