# 🔐 Vault — Ataque de reentrancy y cómo corregirlo

[![Foundry tests](https://github.com/virginiacastellano/Vault/actions/workflows/test.yml/badge.svg)](https://github.com/virginiacastellano/Vault/actions/workflows/test.yml)

Una bóveda de ETH donde cada usuario deposita y retira su propio saldo.
El repo guarda **la versión original vulnerable**, **un test que la ataca** y **el contrato corregido**.

## 🐛 El error

La primera versión de `withdrawAll()` enviaba el ETH *antes* de actualizar el saldo:

```solidity
(bool success, ) = msg.sender.call{value: amount}("");
require(success);
balances[msg.sender] = 0; // demasiado tarde
```

Un contrato malicioso puede volver a llamar a `withdrawAll()` desde su función `receive()` mientras su saldo todavía no es cero, y vaciar la bóveda. Es el mismo tipo de error que causó el hackeo de The DAO en 2016.

El test `test_Exploit_DrainsVulnerableVault` lo reproduce: el atacante deposita **1 ETH** y se lleva **10 ETH**, incluido el dinero de los demás usuarios.

## ✅ La corrección: `src/Vault.sol`

1. **Checks-Effects-Interactions:** el saldo se pone en cero antes de enviar el ETH.
2. **`ReentrancyGuard`** de OpenZeppelin como segunda capa de protección.
3. Errores personalizados y eventos (`Deposited`, `Withdrawn`), más baratos en gas y fáciles de seguir desde fuera de la blockchain.

El test `test_Exploit_FailsOnFixedVault` lanza el mismo ataque contra el contrato corregido: falla y el saldo de cada usuario queda intacto.

## 📁 Estructura

```
src/Vault.sol             # versión segura
src/VulnerableVault.sol   # versión original, solo con fines educativos: NO DESPLEGAR
test/Vault.t.sol          # ataque, tests unitarios y de fuzzing
```

## ▶️ Cómo correrlo

Requiere [Foundry](https://book.getfoundry.sh/).

```bash
git clone --recursive https://github.com/virginiacastellano/Vault.git
cd Vault
forge test -vv
```
