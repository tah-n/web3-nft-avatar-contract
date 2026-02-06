async function main() {
  const [deployer] = await ethers.getSigners();
  
  console.log("Checking account:", deployer.address);
  
  const balance = await ethers.provider.getBalance(deployer.address);
  console.log("Account balance:", ethers.formatEther(balance), "ETH");
  
  if (balance === 0n) {
    console.log("\n⚠️  WARNING: Your account has 0 ETH!");
    console.log("Get free Sepolia ETH from: https://sepoliafaucet.com/");
    console.log("Your address:", deployer.address);
  }
}

main()
  .then(() => process.exit(0))
  .catch((error) => {
    console.error(error);
    process.exit(1);
  });