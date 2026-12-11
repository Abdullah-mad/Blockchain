# Assignment 19: Custom stablecoin - minting fee and UUPS upgrade

## Task

Build a collateral-backed stablecoin that charges a flat $1 per successful mint and sends the fee to the treasury. For the UUPS version, deploy V1 with fee-free minting and open a borrower position. Upgrade the engine to V2 to introduce the fee. Verify that the proxy address, collateral, and debt are preserved and that the next mint sends $1 to the treasury.
