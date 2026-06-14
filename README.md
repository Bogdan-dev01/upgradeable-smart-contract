# UUPS Upgradeable Contracts

![Solidity](https://img.shields.io/badge/Solidity-0.8.x-blue)
![Foundry](https://img.shields.io/badge/Built%20with-Foundry-orange)
![OpenZeppelin](https://img.shields.io/badge/OpenZeppelin-UUPS-green)

An educational project demonstrating the UUPS (Universal Upgradeable Proxy Standard) upgrade pattern using OpenZeppelin and Foundry.

## Overview

This project demonstrates how smart contracts can be upgraded while preserving state and maintaining a constant user-facing address.

The implementation uses:

* ERC1967 Proxy
* UUPS Upgradeability Pattern
* OpenZeppelin Upgradeable Contracts
* Foundry deployment and upgrade scripts

The project upgrades a simple storage contract from `BoxV1` to `BoxV2`.

---

## Motivation

Traditional smart contracts are immutable.

If a bug is discovered or new functionality is required, a new contract must be deployed and users must migrate manually.

Upgradeable proxy patterns solve this problem by separating:

* Contract Storage
* Contract Logic

This allows the implementation contract to be replaced while preserving state.

---

## Architecture

```text
User
 │
 ▼
Proxy (ERC1967Proxy)
 │
 │ delegatecall
 ▼
Implementation (BoxV1 / BoxV2)
```

### Storage

Stored inside:

```text
ERC1967Proxy
```

### Logic

Stored inside:

```text
BoxV1
BoxV2
```

---

## Contracts

### BoxV1

Initial implementation.

Features:

* Store a number
* Read stored value
* Return version 1

```solidity
function version() external pure returns (uint256) {
    return 1;
}
```

---

### BoxV2

Upgraded implementation.

Adds:

* `setNumber()`
* Version bump

```solidity
function version() external pure returns (uint256) {
    return 2;
}
```

---

## Upgrade Flow

### Initial Deployment

Deploy implementation:

```text
BoxV1
```

Deploy proxy:

```text
ERC1967Proxy
```

Proxy delegates all calls to BoxV1.

---

### Upgrade

Deploy new implementation:

```text
BoxV2
```

Call:

```solidity
upgradeTo(newImplementation)
```

Proxy updates its implementation pointer:

```text
BoxV1
   ↓
BoxV2
```

The proxy address remains unchanged.

---

## Why Storage Is Preserved

The proxy stores all state variables.

Even after upgrading:

```text
Proxy Address
```

remains the same.

Only the implementation address changes.

Because storage stays in the proxy, user data survives upgrades.

---

## Storage Layout Considerations

Upgradeable contracts must preserve storage layout.

Both versions contain:

```solidity
uint256 internal number;
```

This ensures storage slots remain compatible.

Changing variable order can corrupt storage.

Example of a dangerous upgrade:

```solidity
address owner;
uint256 number;
```

This would shift storage slots and potentially destroy existing data.

---

## Security Considerations

One of the most important functions in UUPS contracts is:

```solidity
function _authorizeUpgrade(address newImplementation)
    internal
    override
{}
```

In this educational example the function is intentionally left empty.

This means anyone could perform upgrades.

Production contracts should implement proper access control:

```solidity
function _authorizeUpgrade(address newImplementation)
    internal
    override
    onlyOwner
{}
```

Failing to restrict upgrades is a critical vulnerability.

---

## Deployment

Deploy proxy and initial implementation:

```bash
forge script script/DeployBox.s.sol \
--rpc-url <RPC_URL> \
--private-key <PRIVATE_KEY> \
--broadcast
```

---

## Upgrade

Deploy new implementation and upgrade:

```bash
forge script script/UpgradeBox.s.sol \
--rpc-url <RPC_URL> \
--private-key <PRIVATE_KEY> \
--broadcast
```

---

## Technologies Used

* Solidity
* Foundry
* OpenZeppelin Contracts
* OpenZeppelin Upgradeable Contracts
* ERC1967 Proxy
* UUPS Upgradeability

---

## Learning Objectives

This project was built to practice:

* Proxy patterns
* UUPS upgradeability
* Delegatecall mechanics
* ERC1967 storage slots
* Upgrade authorization
* Storage layout compatibility
* Foundry deployment scripts

---

## Key Takeaways

* Users interact with the proxy, not the implementation.
* Storage lives in the proxy.
* Logic lives in the implementation.
* Upgrades replace logic without changing storage.
* Storage layout must remain compatible between versions.
* Upgrade authorization is a critical security component.

---

## Security Notice

This project is intended for educational purposes only.

The upgrade authorization mechanism is intentionally incomplete and should not be used in production.
