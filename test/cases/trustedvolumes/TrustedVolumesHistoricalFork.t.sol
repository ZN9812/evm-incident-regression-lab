// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

interface VmHistorical {
    function addr(uint256 privateKey) external returns (address);
    function label(address account, string calldata label_) external;
    function prank(address msgSender) external;
    function sign(uint256 privateKey, bytes32 digest) external returns (uint8 v, bytes32 r, bytes32 s);
}

interface IERC20Historical {
    function balanceOf(address account) external view returns (uint256);
    function approve(address spender, uint256 amount) external returns (bool);
    function transfer(address to, uint256 amount) external returns (bool);
}

interface IWETHHistorical is IERC20Historical {
    function withdraw(uint256 amount) external;
}

interface IResolverHistorical {
    function registerAllowedOrderSigner(address signer, bool allowed) external;
}

/// @notice Runs only against a local Ethereum fork at the documented historical block.
contract TrustedVolumesHistoricalForkTest {
    VmHistorical private constant vm = VmHistorical(address(uint160(uint256(keccak256("hevm cheat code")))));

    bytes4 private constant FILL_RFQ_ORDER = 0x4112e1c2;
    bytes32 private constant DOMAIN_SEPARATOR = 0xa4d80e3cd2aa6cf42ef8028f5adea3f05ca71f2cef487c03752ffacc5f401744;
    bytes32 private constant ORDER_TYPEHASH = 0x46e59923f17b5627646501951ad18c29fa5dd0c85596ac8820a64eaa2574d774;

    address private constant PUBLICLY_REPORTED_SOURCE = 0xC3EBDdEa4f69df717a8f5c89e7cF20C1c0389100;
    address private constant DEMO_RECEIVER = 0x000000000000000000000000000000000000bEEF;
    address private constant INVENTORY = 0x9bA0CF1588E1DFA905eC948F7FE5104dD40EDa31;
    address private constant RESOLVER = 0xeEeEEe53033F7227d488ae83a27Bc9A9D5051756;

    IERC20Historical private constant USDC = IERC20Historical(0xA0b86991c6218b36c1d19D4a2e9Eb0cE3606eB48);
    IWETHHistorical private constant WETH = IWETHHistorical(0xC02aaA39b223FE8D0A0e5C4F27eAD9083C756Cc2);
    IERC20Historical private constant USDT = IERC20Historical(0xdAC17F958D2ee523a2206206994597C13D831ec7);
    IERC20Historical private constant WBTC = IERC20Historical(0x2260FAC5E5542a773Aa44fBCfeDf7C193bc2C599);

    uint256 private constant REQUIRED_BLOCK = 25039669;
    uint256 private constant ONE_RAW_USDC = 1;
    uint256 private constant ORDER_EXPIRY = 0x69fbe148;
    uint256 private constant DEMO_SIGNER_KEY = 0xA11CE;
    uint8 private constant EIP712_SIGNATURE = 2;

    uint256 private constant WETH_DRAIN = 1_291_161_105_215_879_179_270;
    uint256 private constant USDT_DRAIN = 206_282_446_876;
    uint256 private constant WBTC_DRAIN = 1_693_910_519;
    uint256 private constant USDC_DRAIN = 1_268_771_488_879;

    receive() external payable {}

    function testPublicRegistrationChangesAuthorizationOnHistoricalFork() external {
        if (!_isExpectedHistoricalFork()) return;

        _label();
        _seedReceiverUsdc();

        (bool beforeOk,) = RESOLVER.call(_wethOrder());
        require(!beforeOk, "order should fail before signer registration");

        vm.prank(DEMO_RECEIVER);
        IResolverHistorical(RESOLVER).registerAllowedOrderSigner(_demoSigner(), true);

        uint256 beforeInventory = WETH.balanceOf(INVENTORY);
        uint256 beforeReceiver = WETH.balanceOf(DEMO_RECEIVER);

        vm.prank(DEMO_RECEIVER);
        (bool afterOk,) = RESOLVER.call(_wethOrder());
        require(afterOk, "order should pass after public signer registration");

        require(beforeInventory - WETH.balanceOf(INVENTORY) == WETH_DRAIN, "wrong WETH inventory delta");
        require(WETH.balanceOf(DEMO_RECEIVER) - beforeReceiver == WETH_DRAIN, "wrong WETH receiver delta");
    }

    function testReportedAssetFlowOnHistoricalFork() external {
        if (!_isExpectedHistoricalFork()) return;

        _label();
        _seedReceiverUsdc();

        uint256 wethBefore = WETH.balanceOf(INVENTORY);
        uint256 usdtBefore = USDT.balanceOf(INVENTORY);
        uint256 wbtcBefore = WBTC.balanceOf(INVENTORY);
        uint256 usdcBefore = USDC.balanceOf(INVENTORY);

        vm.prank(DEMO_RECEIVER);
        IResolverHistorical(RESOLVER).registerAllowedOrderSigner(_demoSigner(), true);

        _fill(_wethOrder());
        _fill(_usdtOrder());
        _fill(_wbtcOrder());
        _fill(_usdcOrder());

        require(wethBefore - WETH.balanceOf(INVENTORY) == WETH_DRAIN, "wrong WETH delta");
        require(usdtBefore - USDT.balanceOf(INVENTORY) == USDT_DRAIN, "wrong USDT delta");
        require(wbtcBefore - WBTC.balanceOf(INVENTORY) == WBTC_DRAIN, "wrong WBTC delta");
        require(usdcBefore - USDC.balanceOf(INVENTORY) == USDC_DRAIN - 4, "wrong USDC net delta");

        require(WETH.balanceOf(DEMO_RECEIVER) == WETH_DRAIN, "wrong receiver WETH");
        require(USDT.balanceOf(DEMO_RECEIVER) == USDT_DRAIN, "wrong receiver USDT");
        require(WBTC.balanceOf(DEMO_RECEIVER) == WBTC_DRAIN, "wrong receiver WBTC");
        require(USDC.balanceOf(DEMO_RECEIVER) == USDC_DRAIN, "wrong receiver USDC");
    }

    function _fill(bytes memory data) internal {
        vm.prank(DEMO_RECEIVER);
        (bool ok, bytes memory ret) = RESOLVER.call(data);
        require(ok, string(ret));
    }

    function _wethOrder() internal returns (bytes memory) {
        return _signedOrder(address(WETH), WETH_DRAIN, 1);
    }

    function _usdtOrder() internal returns (bytes memory) {
        return _signedOrder(address(USDT), USDT_DRAIN, 2);
    }

    function _wbtcOrder() internal returns (bytes memory) {
        return _signedOrder(address(WBTC), WBTC_DRAIN, 3);
    }

    function _usdcOrder() internal returns (bytes memory) {
        return _signedOrder(address(USDC), USDC_DRAIN, 4);
    }

    function _signedOrder(address sellToken, uint256 quotedSellAmount, uint256 nonce) internal returns (bytes memory) {
        (uint8 v, bytes32 r, bytes32 s) = vm.sign(
            DEMO_SIGNER_KEY,
            _orderDigest(address(USDC), sellToken, ONE_RAW_USDC, quotedSellAmount, DEMO_RECEIVER, nonce)
        );

        return abi.encodeWithSelector(
            FILL_RFQ_ORDER,
            address(USDC),
            sellToken,
            ONE_RAW_USDC,
            quotedSellAmount,
            DEMO_RECEIVER,
            INVENTORY,
            ORDER_EXPIRY,
            nonce,
            v,
            r,
            s,
            EIP712_SIGNATURE
        );
    }

    function _orderDigest(
        address buyToken,
        address sellToken,
        uint256 buyAmount,
        uint256 quotedSellAmount,
        address receiver,
        uint256 nonce
    ) internal pure returns (bytes32) {
        bytes32 structHash = keccak256(
            abi.encode(
                ORDER_TYPEHASH,
                buyToken,
                sellToken,
                buyAmount,
                quotedSellAmount,
                receiver,
                INVENTORY,
                ORDER_EXPIRY,
                nonce
            )
        );
        return keccak256(abi.encodePacked("\x19\x01", DOMAIN_SEPARATOR, structHash));
    }

    function _demoSigner() internal returns (address) {
        return vm.addr(DEMO_SIGNER_KEY);
    }

    function _seedReceiverUsdc() internal {
        vm.prank(PUBLICLY_REPORTED_SOURCE);
        USDC.transfer(DEMO_RECEIVER, 4);
        vm.prank(DEMO_RECEIVER);
        USDC.approve(RESOLVER, 4);
    }

    function _label() internal {
        vm.label(PUBLICLY_REPORTED_SOURCE, "publicly reported source");
        vm.label(DEMO_RECEIVER, "demo receiver");
        vm.label(_demoSigner(), "demo signer");
        vm.label(INVENTORY, "TrustedVolumes inventory");
        vm.label(RESOLVER, "TrustedVolumes RFQ proxy");
        vm.label(address(USDC), "USDC");
        vm.label(address(WETH), "WETH");
        vm.label(address(USDT), "USDT");
        vm.label(address(WBTC), "WBTC");
    }

    function _isExpectedHistoricalFork() internal view returns (bool) {
        return block.chainid == 1 && block.number == REQUIRED_BLOCK;
    }
}
