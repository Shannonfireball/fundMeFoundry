-include .env

build:; forge build

deploy-sepolia:
	forge script script/DeployFundMe.s.sol:DeployFundMe --rpc-url $(SEPOLIA_RPC_URL) --private-key $(PRIVATE_KEY_METAMASK_ETH) --broadcast --verify --etherscan-api-key $(ETHER_SCAN_API_KEY) -vvvv