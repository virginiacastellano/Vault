# Vault — Reentrancy: exploit & fix

[![Foundry tests](https://github.com/virginiacastellano/Vault/actions/workflows/test.yml/badge.svg)](https://github.com/virginiacastellano/Vault/actions/workflows/test.yml)

A minimal ETH vault where users deposit and withdraw their own balance.
The repo keeps the **original vulnerable version**, a **test that exploits it**, and the **fixed contract**.

## The bug

The first version of `withdrawAll()` sent ETH *before* updating the balance:

```solidity
(bool success, ) = msg.sender.call{value: amount}("");
require(success);
balances[msg.sender] = 0; // too late
```

A malicious contract can re-enter `withdrawAll()` from its `receive()` function while its balance is still non-zero, and drain the vault — the same class of bug behind The DAO hack (2016).

`test_Exploit_DrainsVulnerableVault` reproduces it: the attacker deposits **1 ETH** and leaves with **10 ETH**, including other users' funds.

## The fix — `src/Vault.sol`

1. **Checks-Effects-Interactions** — the balance is set to zero before the external call.
2. **`ReentrancyGuard`** (OpenZeppelin) — defense in depth on `withdrawAll()`.
3. Custom errors and events (`Deposited`, `Withdrawn`) for cheaper reverts and off-chain indexing.

`test_Exploit_FailsOnFixedVault` runs the same attack against the fixed contract: it reverts and every user's balance is intact.

## Structure

```
src/Vault.sol             # secure version
src/VulnerableVault.sol   # original version — educational only, DO NOT DEPLOY
test/Vault.t.sol          # exploit, unit and fuzz tests
```

## Run it

Requires [Foundry](https://book.getfoundry.sh/).

```bash
forge install foundry-rs/forge-std OpenZeppelin/openzeppelin-contracts
forge test -vv
```
