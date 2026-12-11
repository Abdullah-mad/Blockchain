// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @title EIP191Verifier
/// @notice Verifies personal_sign / eth_sign message signatures (EIP-191 version 0x45).
contract EIP191Verifier {
    uint256 private constant SECP256K1_HALF_N =
        0x7fffffffffffffffffffffffffffffff5d576e7357a4501ddfe92f46681b20a0;

    function getMessageHash(string calldata message) public pure returns (bytes32) {
        bytes memory messageBytes = bytes(message);
        return keccak256(abi.encodePacked(
            "\x19Ethereum Signed Message:\n",
            _toString(messageBytes.length),
            messageBytes
        ));
    }

    function recoverSigner(string calldata message, bytes calldata signature)
        public pure returns (address)
    {
        require(signature.length == 65, "Invalid signature length");
        bytes32 r;
        bytes32 s;
        uint8 v;
        assembly {
            r := calldataload(signature.offset)
            s := calldataload(add(signature.offset, 32))
            v := byte(0, calldataload(add(signature.offset, 64)))
        }
        require(uint256(s) <= SECP256K1_HALF_N, "Malleable signature");
        require(v == 27 || v == 28, "Invalid v");
        return ecrecover(getMessageHash(message), v, r, s);
    }

    function verify(address expectedSigner, string calldata message, bytes calldata signature)
        external pure returns (bool)
    {
        return expectedSigner != address(0) && recoverSigner(message, signature) == expectedSigner;
    }

    function _toString(uint256 value) private pure returns (string memory) {
        if (value == 0) return "0";
        uint256 temp = value;
        uint256 digits;
        while (temp != 0) { digits++; temp /= 10; }
        bytes memory buffer = new bytes(digits);
        while (value != 0) {
            digits--;
            buffer[digits] = bytes1(uint8(48 + value % 10));
            value /= 10;
        }
        return string(buffer);
    }
}
