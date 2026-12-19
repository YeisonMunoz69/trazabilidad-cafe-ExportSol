const privateKey = process.env.BLOCKCHAIN_PRIVATE_KEY?.trim();

/** @type import('hardhat/config').HardhatUserConfig */
module.exports = {
  solidity: "0.8.17",
  networks: {
    ganache: {
      url: "http://127.0.0.1:7545",
      accounts: privateKey ? [privateKey] : []
    }
  }
};
