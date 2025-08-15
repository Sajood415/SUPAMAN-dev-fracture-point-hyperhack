// hardhat.config.js
require('dotenv').config();
require("@nomicfoundation/hardhat-toolbox");

let secrets = {};
try { secrets = require("./hardhat.secrets.js"); } catch (e) {}

module.exports = {
  solidity: {
    version: "0.8.24",
    settings: {
      optimizer: { enabled: true, runs: 200 },
    },
  },
  networks: {
    hardhat: {},
    localhost: { url: "http://127.0.0.1:8545" },
    hyperionTestnet: {
      url: secrets.HYPERION_RPC_URL || process.env.HYPERION_RPC_URL || "https://hyperion-testnet.metisdevops.link",
      chainId: 133717,
      accounts: secrets.PRIVATE_KEY ? [secrets.PRIVATE_KEY] : (process.env.PRIVATE_KEY ? [process.env.PRIVATE_KEY] : []),
      gasPrice: 1000000000,
    },
  },
};
