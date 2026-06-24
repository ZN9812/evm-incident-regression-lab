// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

interface IERC20Patched {
    function transferFrom(address from, address to, uint256 amount) external returns (bool);
}

/// @notice Defensive reference that binds signer authority to the debited inventory.
/// @dev This is an educational patch pattern, not a production-ready RFQ implementation.
contract PatchedTrustedVolumesRfq {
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

    mapping(address inventory => mapping(address signer => bool allowed)) public allowedInventorySigner;
    mapping(address inventory => mapping(bytes32 orderHash => bool filled)) public orderStatus;

    event InventorySignerUpdated(address indexed inventory, address indexed signer, bool allowed);
    event OrderFilled(address indexed signer, bytes32 indexed orderHash, address receiver, address inventory);

    function registerAllowedOrderSigner(address signer, bool allowed) external {
        allowedInventorySigner[msg.sender][signer] = allowed;
        emit InventorySignerUpdated(msg.sender, signer, allowed);
    }

    function fillOrder(RfqOrder calldata order) external {
        bytes32 orderHash = hashOrder(order);
        address signer = ecrecover(orderHash, order.v, order.r, order.s);

        require(signer != address(0), "Rfq: invalid signer");
        require(allowedInventorySigner[order.inventory][signer], "Rfq: signer not allowed for inventory");
        require(block.timestamp <= order.expiry, "Rfq: expired");
        require(!orderStatus[order.inventory][orderHash], "Rfq: filled");

        orderStatus[order.inventory][orderHash] = true;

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
            token.call(abi.encodeWithSelector(IERC20Patched.transferFrom.selector, from, to, amount));
        require(ok, "token transfer reverted");
        require(ret.length == 0 || abi.decode(ret, (bool)), "token transfer failed");
    }
}
