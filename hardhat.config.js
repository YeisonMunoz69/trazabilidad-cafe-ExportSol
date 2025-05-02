/** @type import('hardhat/config').HardhatUserConfig */
module.exports = {
  solidity: "0.8.17",
  networks: {
    ganache: {
      url: "http://127.0.0.1:7545",
      accounts: ["0x57e649c6d1e2ac96ea261bfaa6ca442c477d482acf7c22c161ecd0c0ce859763"]
    }
  }
};