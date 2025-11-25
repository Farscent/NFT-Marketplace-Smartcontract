import { network } from "hardhat";

async function main() {
  // Connect to the network selected by --network (e.g. sepolia)
  const { ethers, networkName } = await network.connect();

  console.log(`Deploying MyNFT and NFTMarketplace to ${networkName}...`);

  // 1. Deploy MyNFT
  const myNft = await ethers.deployContract("MyNFT");
  await myNft.waitForDeployment();
  const myNftAddress = await myNft.getAddress();
  console.log("MyNFT deployed to:", myNftAddress);

  // 2. Deploy NFTMarketplace
  const marketplace = await ethers.deployContract("NFTMarketplace");
  await marketplace.waitForDeployment();
  const marketplaceAddress = await marketplace.getAddress();
  console.log("NFTMarketplace deployed to:", marketplaceAddress);

  console.log("✅ Deployment complete!");
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
