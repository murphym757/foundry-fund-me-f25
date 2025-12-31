// 1. Deploy mocks when we are on a local anvil chain
// 2. Keep track of contract addresses across different chains
// Sepolia ETH/USD
//MAinnet ETH/USD

// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

import { Script } from "forge-std/Script.sol";
import { MockV3Aggregator } from "../test/mocks/MockV3Aggregator.sol";
import { Constants } from "../src/libraries/ChainIds.sol";
import { PriceFeeds } from "../src/libraries/PriceFeeds.sol";

contract HelperConfig is Script {
    // If we are on a local anvil chain, we deploy mocks
    // Otherwise, grab the existing address from the live network
    NetworkConfig public activeNetworkConfig;
    uint8 public constant DECIMALS = 18;
    int256 public constant INITIAL_PRICE = 2000e18;

    struct NetworkConfig {
        address priceFeed; //ETH/USD priceter feed address
    }
    constructor() {
        // 11155111 is the Ethereum Sepolia chain id
        if (block.chainid == Constants.SEPOLIA) {
            activeNetworkConfig = getSepoliaEthConfig();
        } else if (block.chainid == Constants.MAINNET) {
            activeNetworkConfig = getMainnetEthConfig();
        } else {
            activeNetworkConfig = getOrCreateAnvilEthConfig();
        }
    }
    
    function getSepoliaEthConfig() public pure returns (NetworkConfig memory) {
        // Price feed address for Sepolia ETH/USD
        // vrf address
        // gas price
        NetworkConfig memory sepoliaConfig = NetworkConfig({
            priceFeed: PriceFeeds.SEPOLIA_ETH_USD
        });
        return sepoliaConfig;
    }

    function getMainnetEthConfig() public pure returns (NetworkConfig memory) {
        // Price feed address for Sepolia ETH/USD
        // vrf address
        // gas price
        NetworkConfig memory ethConfig = NetworkConfig({
            priceFeed: PriceFeeds.MAINNET_ETH_USD
        });
        return ethConfig;
    }

    function getOrCreateAnvilEthConfig() public returns (NetworkConfig memory) {
        if (activeNetworkConfig.priceFeed != address(0)) {
            return activeNetworkConfig;
        }

        vm.startBroadcast();
        MockV3Aggregator mockPriceFeed = new MockV3Aggregator(DECIMALS, INITIAL_PRICE);
        vm.stopBroadcast();

        NetworkConfig memory anvilConfig = NetworkConfig({
            priceFeed: address(mockPriceFeed)
        });
        return anvilConfig;
    }
}