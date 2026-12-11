// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @title EIP712PaymentVerifier
/// @notice Verifies typed payment authorizations bound to this chain and contract.
contract EIP712PaymentVerifier {
    bytes32 private constant DOMAIN_TYPEHASH =
        keccak256("EIP712Domain(string name,string version,uint256 chainId,address verifyingContract)");
    bytes32 private constant PAYMENT_TYPEHASH =
        keccak256("Payment(address recipient,uint256 amount,uint256 nonce,uint256 deadline)");

    string public constant NAME = "AssignmentPayment";
    string public constant VERSION = "1";
    mapping(address => uint256) public nonces;

    event PaymentAuthorizationVerified(address indexed signer, address indexed recipient, uint256 amount, uint256 nonce);

    function domainSeparator() public view returns (bytes32) {
        return keccak256(abi.encode(
            DOMAIN_TYPEHASH,
            keccak256(bytes(NAME)),
            keccak256(bytes(VERSION)),
            block.chainid,
            address(this)
        ));
    }

    function verifyAndConsume(
        address expectedSigner,
        address recipient,
        uint256 amount,
        uint256 nonce,
        uint256 deadline,
        uint8 v,
        bytes32 r,
        bytes32 s
    ) external returns (bool) {
        require(block.timestamp <= deadline, "Signature expired");
        require(nonce == nonces[expectedSigner], "Invalid nonce");
        bytes32 structHash = keccak256(abi.encode(
            PAYMENT_TYPEHASH, recipient, amount, nonce, deadline
        ));
        bytes32 digest = keccak256(abi.encodePacked("\x19\x01", domainSeparator(), structHash));
        address signer = ecrecover(digest, v, r, s);
        require(signer != address(0) && signer == expectedSigner, "Invalid signer");
        nonces[expectedSigner] = nonce + 1;
        emit PaymentAuthorizationVerified(signer, recipient, amount, nonce);
        return true;
    }
}
