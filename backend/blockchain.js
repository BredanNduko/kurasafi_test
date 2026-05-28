const Web3 = require('web3');
const fs = require('fs');
require('dotenv').config();

class BlockchainService {
    constructor() {
        this.web3 = new Web3(process.env.BLOCKCHAIN_RPC_URL || 'http://localhost:8545');
        this.contractAddress = process.env.CONTRACT_ADDRESS;
        this.contractABI = JSON.parse(fs.readFileSync('./contracts/abi.json', 'utf8'));
        this.contract = new this.web3.eth.Contract(this.contractABI, this.contractAddress);
    }

    async getBlockNumber() { return await this.web3.eth.getBlockNumber(); }

    async getTransaction(txHash) { return await this.web3.eth.getTransaction(txHash); }

    async getTransactionReceipt(txHash) { return await this.web3.eth.getTransactionReceipt(txHash); }

    async callContractMethod(methodName, params, fromAddress) {
        try {
            const result = await this.contract.methods[methodName](...params).call({ from: fromAddress });
            return { success: true, data: result };
        } catch (error) { return { success: false, error: error.message }; }
    }

    async sendTransaction(methodName, params, fromAddress, privateKey) {
        try {
            const tx = await this.contract.methods[methodName](...params);
            const gas = await tx.estimateGas({ from: fromAddress });
            const gasPrice = await this.web3.eth.getGasPrice();
            const nonce = await this.web3.eth.getTransactionCount(fromAddress);
            const signedTx = await this.web3.eth.accounts.signTransaction({ to: this.contractAddress, data: tx.encodeABI(), gas, gasPrice, nonce }, privateKey);
            const receipt = await this.web3.eth.sendSignedTransaction(signedTx.rawTransaction);
            return { success: true, transactionHash: receipt.transactionHash, blockNumber: receipt.blockNumber };
        } catch (error) { return { success: false, error: error.message }; }
    }

    async verifyVote(voteHash) {
        return await this.callContractMethod('verifyVote', [voteHash], process.env.ADMIN_ADDRESS);
    }

    async getElectionResults(electionId) {
        return await this.callContractMethod('getResults', [electionId], process.env.ADMIN_ADDRESS);
    }
}

module.exports = new BlockchainService();