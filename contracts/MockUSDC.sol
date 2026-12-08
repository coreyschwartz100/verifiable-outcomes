// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {ERC20} from "@openzeppelin/contracts@5.6.1/token/ERC20/ERC20.sol";
import {Ownable} from "@openzeppelin/contracts@5.6.1/access/Ownable.sol";

/// @title MockUSDC
/// @notice Demo stablecoin for the Verifiable Outcomes class project.
///         6 decimals like real USDC. It has no value and only the deployer can mint.
contract MockUSDC is ERC20, Ownable {
    constructor() ERC20("Mock USD Coin", "mUSDC") Ownable(msg.sender) {}

    function decimals() public pure override returns (uint8) {
        return 6;
    }

    /// @notice Mint whole dollars (e.g. 10000 = $10,000) to keep Remix inputs simple.
    function mintDollars(address to, uint256 dollars) external onlyOwner {
        _mint(to, dollars * 10 ** 6);
    }
}
