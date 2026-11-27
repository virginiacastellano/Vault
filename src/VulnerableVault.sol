// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

/// @title VulnerableVault
/// @notice ⚠️ INTENTIONALLY VULNERABLE — kept for educational purposes only. DO NOT DEPLOY.
/// @dev This was the original version of the vault. `withdrawAll` sends ETH before
///      updating the balance, so a malicious contract can re-enter and drain the vault.
///      See test/Vault.t.sol for the exploit and src/Vault.sol for the fix.
contract VulnerableVault {
    mapping(address => uint256) public balances;

    function deposit() external payable {
        balances[msg.sender] += msg.value;
    }

    function withdrawAll() external {
        uint256 amount = balances[msg.sender];

        // BUG: external call happens before the state update
        (bool success, ) = msg.sender.call{value: amount}("");
        require(success, "Transfer failed.");

        balances[msg.sender] = 0;
    }
}
