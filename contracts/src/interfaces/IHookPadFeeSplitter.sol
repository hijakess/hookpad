// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

interface IHookPadFeeSplitter {
    function distributeFee(uint256 amount) external;
    function lpShare() external view returns (uint256);
    function bountyShare() external view returns (uint256);
    function protocolShare() external view returns (uint256);
}
