# Stacking-contract

A small Foundry project implementing stacking/staking contracts with an upgradeable version and accompanying deployment scripts and tests.

## Repository structure

- `src/`
	- `Stacking.sol` — original stacking contract.
	- `UpgradedStacking.sol` — upgraded/extension of the stacking contract.
- `script/`
	- `DeployScript.s.sol` — deployment script for the base contract.
	- `DeployUpgradedScript.s.sol` — deployment script for the upgraded contract.
- `test/`
	- `unit/` — unit tests (e.g. `StackingTest.t.sol`, `UpgradedStacking.t.sol`).
	- `Script/` — tests that run deployment scripts.
	- `mock/` — test mocks used by unit tests.
- `lib/` — external dependencies (e.g. `forge-std`, OpenZeppelin packages).

## Quick start (Foundry)

This project uses Foundry. If you don't have Foundry installed, follow the instructions at https://getfoundry.sh.

1. Install dependencies (if you use remappings or submodules):

	 # ensure remappings and libs are available
	 forge install

2. Compile:

```bash
forge build
```

3. Run tests:

```bash
forge test
```

To run a specific test file or test, use `-m`/`-g` or pass the path; for example:

```bash
forge test --match-path test/unit/StackingTest.t.sol
```

## Contracts

- `Stacking.sol`: Core stacking/staking logic. Review the contract for functions to stake, withdraw, and manage rewards (see contract comments for details).
- `UpgradedStacking.sol`: An upgraded version intended to replace or extend `Stacking.sol`. Use the `DeployUpgradedScript.s.sol` script to deploy or to test upgrade flows.

## Deployment scripts

The `script/` folder contains deploy scripts written for Foundry's script runner. Use `forge script` to deploy locally or to a testnet. Example (local broadcast):

```bash
forge script script/DeployScript.s.sol:DeployScript --fork-url <RPC_URL> -vvvv
```

Replace `<RPC_URL>` with your network RPC when broadcasting to a live network.

## Tests

Unit tests are located under `test/unit`. Script-level tests that exercise deployment lives under `test/Script`.

When adding tests, follow the repository's existing style (Forge + `forge-std` usage).

## Notes for contributors

- Keep contracts small and well-documented.
- If changing public storage layout for upgradeable contracts, follow upgrade safety patterns (gap variables or OpenZeppelin's upgradeable patterns).
- Run `forge fmt` to keep formatting consistent.

## Contact / License

See `foundry.toml` or top-level files for license and dependency information.

---

If you'd like, I can extend this README with:
- A short diagram of the staking flows.
- Example scripts showing how to interact with the deployed contract (JS/TS or Python).
- A section documenting public contract functions and events extracted from the sources.
