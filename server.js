const express = require('express');
const cors = require('cors');
const { ethers } = require('ethers');
const path = require('path');
const fs = require('fs');

// --- SERVER CONFIGURATION ---
// IMPORTANT: Replace with your wallet's private key. This key will sign farmer transactions.
const privateKey = '0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80'; // Replace with a valid private key
// IMPORTANT: Replace with the deployed contract address.
const contractAddress = "0x5FbDB2315678afecb367f032d93F642f64180aa3";
// IMPORTANT: Paste your contract's ABI here.
const abi = JSON.parse(fs.readFileSync(path.resolve(__dirname, 'abi.json'), 'utf8'));

const app = express();
const PORT = 3000;

app.use(cors());
app.use(express.json());

// Set up a provider and wallet (using ethers v5 syntax for compatibility with the frontend)
const provider = new ethers.providers.JsonRpcProvider('https://mainnet.infura.io/v3/54a28e24ac5c4fa0ab4d2c69828e2915'); // Replace with your Infura URL
const wallet = new ethers.Wallet(privateKey, provider);
const contract = new ethers.Contract(contractAddress, abi, wallet);

// --- API ENDPOINTS ---

// Endpoint for farmers to create a new batch
app.post('/api/create-batch', async (req, res) => {
    try {
        const { cropType, quantity, harvestDate, farmLocation, farmerAddress } = req.body;
        const batchId = `FR-${farmerAddress.slice(2, 6).toUpperCase()}-${Date.now()}`;

        // Call the smart contract function on behalf of the farmer
        const tx = await contract.createBatchFromClient(batchId, cropType, quantity, harvestDate, farmLocation, farmerAddress);
        await tx.wait(); // Wait for the transaction to be mined

        res.status(200).json({ success: true, batchId, transactionHash: tx.hash });
    } catch (error) {
        console.error("Error creating batch from server:", error);
        res.status(500).json({ success: false, message: 'Failed to create batch', error: error.message });
    }
});

app.get('/', (req, res) => {
    res.sendFile(path.join(__dirname, 'index.html'));
});

app.listen(PORT, () => {
    console.log(`Server is running at http://localhost:${PORT}`);
});