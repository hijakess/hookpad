// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

import "./BondingCurve.sol";

/// @title HookPadFactory
/// @notice Deploys BondingCurve + Token for new launches
contract HookPadFactory {
    // --- Events ---
    event Launch(
        address indexed creator,
        address indexed curve,
        address indexed token,
        string name,
        string symbol
    );

    // --- State ---
    address public treasury;
    uint256 public totalLaunches;
    mapping(uint256 => address) public launches;

    constructor(address treasury_) {
        require(treasury_ != address(0), "Invalid treasury");
        treasury = treasury_;
    }

    /// @notice Launch a new token via bonding curve
    /// @return curve Address of the bonding curve contract
    /// @return tokenAddr Address of the deployed token
    function launch() external returns (address payable curve, address tokenAddr) {
        BondingCurve newCurve = new BondingCurve(treasury);
        tokenAddr = address(newCurve.token());

        uint256 id = totalLaunches++;
        launches[id] = address(newCurve);

        emit Launch(msg.sender, address(newCurve), tokenAddr, "HookPad Token", "TEST");
        return (payable(address(newCurve)), tokenAddr);
    }

    function getLaunch(uint256 id) external view returns (address) {
        return launches[id];
    }
}
