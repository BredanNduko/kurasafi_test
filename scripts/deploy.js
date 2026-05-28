const hre = require("hardhat");

async function main() {
    console.log("Deploying BlockVote contracts...");
    
    const VotingContract = await hre.ethers.getContractFactory("TransparentVoting");
    const votingContract = await VotingContract.deploy();
    await votingContract.waitForDeployment();
    console.log("TransparentVoting deployed to:", await votingContract.getAddress());
    
    const SoulboundNFT = await hre.ethers.getContractFactory("SoulboundNFT");
    const soulboundNFT = await SoulboundNFT.deploy();
    await soulboundNFT.waitForDeployment();
    console.log("SoulboundNFT deployed to:", await soulboundNFT.getAddress());
    
    console.log("\n✅ Deployment complete!");
    console.log("Contract Addresses:");
    console.log(`VotingContract: ${await votingContract.getAddress()}`);
    console.log(`SoulboundNFT: ${await soulboundNFT.getAddress()}`);
}

main().catch((error) => {
    console.error(error);
    process.exitCode = 1;
});