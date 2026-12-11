# Blockchain & Smart Contract Development — Assignments

This repository contains the 21 assignments from the supplied **Blockchain & Smart Contract Development** assignment list.

## Assignment files

1. [Blockchain fundamentals](assignments/01-blockchain-fundamentals.md)
2. [Solidity programming](assignments/02-solidity-programming.md)
3. [Fund Me contract](assignments/03-fund-me-contract.md)
4. [ERC-20 token](assignments/04-erc20-token.md)
5. [ERC-721 NFT](assignments/05-erc721-nft.md)
6. [NFT marketplace](assignments/06-nft-marketplace.md)
7. [Factory contract](assignments/07-factory-contract.md)
8. [Foundry development, testing, and deployment](assignments/08-foundry-development-testing-deployment.md)
9. [Decentralized lottery](assignments/09-decentralized-lottery.md)
10. [Multisignature wallet](assignments/10-multisignature-wallet.md)
11. [EIP-191 — Signed data](assignments/11-eip-191-signed-data.md)
12. [EIP-712 — Typed structured data](assignments/12-eip-712-typed-structured-data.md)
13. [EIP-3009 — Transfer with authorization](assignments/13-eip-3009-transfer-with-authorization.md)
14. [Low-level call — call()](assignments/14-low-level-call.md)
15. [Delegate call — delegatecall()](assignments/15-delegatecall.md)
16. [UUPS upgradeable proxy](assignments/16-uups-upgradeable-proxy.md)
17. [Wrapped Ethereum (WETH)](assignments/17-wrapped-ethereum-weth.md)
18. [Collateral-backed stablecoin — Patrick Collins project](assignments/18-collateral-backed-stablecoin.md)
19. [Custom stablecoin - minting fee and UUPS upgrade](assignments/19-custom-stablecoin-minting-fee-uups.md)
20. [Chainlink CCIP token bridge](assignments/20-chainlink-ccip-token-bridge.md)
21. [Custom cross-chain bridge](assignments/21-custom-cross-chain-bridge.md)

## Notes

Assignment briefs are stored in `assignments/`; Solidity sources are in `contracts/`.

## Current Solidity sources

- `02-SimpleStorageWithEvent.sol`
- `03-FundMe.sol`
- `04-AbdullahToken.sol`
- `05-SimpleNFT.sol`
- `06-MyNFT.sol` and `06-TokenToNFT.sol`
- `07-Factory.sol`
- `08-FoundryCounter.sol`
- `10-MultisigWallet.sol`
- `11-EIP191Verifier.sol`
- `12-EIP712PaymentVerifier.sol`
- `13-EIP3009Token.sol`
- `14-CallDemo.sol`
- `15-DelegateCallDemo.sol`
- `16-UUPSCounterV1.sol` and `16-UUPSCounterV2.sol`
- `17-WETH.sol`
- `21-CustomCrossChainBridge.sol`

Assignment 1 is primarily a Bitcoin/Ethereum network-concepts exercise, so it needs a written transaction trace rather than a Solidity contract. Assignments 9, 18, 19, and 20 still need their Chainlink/stablecoin implementations. Automated tests and full end-to-end verification are also still in progress.

## Foundry setup

This project targets Solidity 0.8.24 and OpenZeppelin Contracts 5.6.1.

```bash
forge install foundry-rs/forge-std
forge install OpenZeppelin/openzeppelin-contracts@v5.6.1
forge install OpenZeppelin/openzeppelin-contracts-upgradeable@v5.6.1
forge build
forge test -vv
```

Do not treat a contract as verified until `forge build` and its tests pass in your local environment.
