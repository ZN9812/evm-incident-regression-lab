// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

interface IERC20Like {
    function transferFrom(address from, address to, uint256 amount) external returns (bool);
}

/// @notice Readable reconstruction of the reported TrustedVolumes RFQ authorization failure.
/// @dev This is not byte-for-byte deployed source. It models the relevant control flow.
contract ReconstructedTrustedVolumesRfq {
    struct RfqOrder {
        address buyToken;
        address sellToken;
        uint256 buyAmount;
        uint256 quotedSellAmount;
        address receiver;
        address inventory;
        uint256 expiry;
        uint256 nonce;
        uint8 v;
        bytes32 r;
        bytes32 s;
    }

    mapping(address maker => mapping(address signer => bool allowed)) public allowedOrderSigner;
    mapping(address maker => mapping(bytes32 orderHash => uint32 status)) public orderStatus;

    event OrderFilled(address indexed signer, bytes32 indexed orderHash, address receiver, address inventory);

    function registerAllowedOrderSigner(address signer, bool allowed) external {
        allowedOrderSigner[msg.sender][signer] = allowed;
    }

    function fillReconstructedOrder(RfqOrder calldata order) external {
        bytes32 orderHash = hashOrder(order);
        address signer = ecrecover(orderHash, order.v, order.r, order.s);

        require(allowedOrderSigner[order.receiver][signer], "Rfq: signer not allowed for receiver");
        require(block.timestamp <= order.expiry, "Rfq: expired");
        require(orderStatus[order.receiver][orderHash] == 0, "Rfq: filled");

        orderStatus[order.receiver][orderHash] = uint32(order.nonce);

        _safeTransferFrom(order.sellToken, order.inventory, order.receiver, order.quotedSellAmount);
        _safeTransferFrom(order.buyToken, order.receiver, order.inventory, order.buyAmount);

        emit OrderFilled(signer, orderHash, order.receiver, order.inventory);
    }

    function hashOrder(RfqOrder calldata order) public view returns (bytes32) {
        return keccak256(
            abi.encode(
                block.chainid,
                address(this),
                order.buyToken,
                order.sellToken,
                order.buyAmount,
                order.quotedSellAmount,
                order.receiver,
                order.inventory,
                order.expiry,
                order.nonce
            )
        );
    }

    function _safeTransferFrom(address token, address from, address to, uint256 amount) internal {
        (bool ok, bytes memory ret) =
            token.call(abi.encodeWithSelector(IERC20Like.transferFrom.selector, from, to, amount));
        require(ok, "token transfer reverted");
        require(ret.length == 0 || abi.decode(ret, (bool)), "token transfer failed");
    }
}
