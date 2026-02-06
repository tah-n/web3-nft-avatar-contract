const hre = require("hardhat");

async function main() {
  console.log("Starting deployment...\n");

  // Get deployer account
  const [deployer] = await hre.ethers.getSigners();
  console.log("Deploying contracts with account:", deployer.address);

  // Check balance
  const balance = await hre.ethers.provider.getBalance(deployer.address);
  console.log("Account balance:", hre.ethers.formatEther(balance), "ETH\n");

  if (balance === 0n) {
    console.error("❌ Error: Account has no ETH!");
    console.error("Get free Sepolia ETH from: https://sepoliafaucet.com/");
    console.error("Your address:", deployer.address);
    process.exit(1);
  }

  // Deploy contract
  console.log("Deploying AvatarNFT contract...");
  
  const AvatarNFT = await hre.ethers.getContractFactory("AvatarNFT");
  const avatarNFT = await AvatarNFT.deploy();

  console.log("Waiting for deployment...");
  await avatarNFT.waitForDeployment();

  const contractAddress = await avatarNFT.getAddress();
  
  console.log("\n✅ AvatarNFT deployed successfully!");
  console.log("📍 Contract Address:", contractAddress);
  console.log("\n📝 Save this address for your frontend!");
  console.log("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━");
  console.log("Contract Address:", contractAddress);
  console.log("Network:", hre.network.name);
  console.log("Deployer:", deployer.address);
  console.log("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━");
  
  // Wait for block confirmations
  console.log("\nWaiting for block confirmations...");
  await avatarNFT.deploymentTransaction().wait(5);
  console.log("✅ Confirmed!\n");

  // Verify contract (if on testnet/mainnet and etherscan key exists)
  if (hre.network.name !== "hardhat" && hre.network.name !== "localhost") {
    console.log("To verify your contract, run:");
    console.log(`npx hardhat verify --network ${hre.network.name} ${contractAddress}`);
  }
}

main()
  .then(() => process.exit(0))
  .catch((error) => {
    console.error("\n❌ Deployment failed!");
    console.error(error);
    process.exit(1);
  });