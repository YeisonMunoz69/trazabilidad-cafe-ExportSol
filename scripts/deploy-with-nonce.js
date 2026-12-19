const { ethers } = require("ethers");
const fs = require("fs");
const path = require("path");

async function main() {
  const privateKey = process.env.BLOCKCHAIN_PRIVATE_KEY?.trim();
  if (!privateKey || !/^(0x)?[0-9a-f]{64}$/i.test(privateKey)) {
    throw new Error("Define BLOCKCHAIN_PRIVATE_KEY con la clave de una cuenta desechable de Ganache.");
  }
  const provider = new ethers.JsonRpcProvider("http://127.0.0.1:7545");
  let wallet;
  try {
    wallet = new ethers.Wallet(privateKey, provider);
  } catch {
    throw new Error("La clave local de Ganache no es válida.");
  }

  console.log("Cuenta de despliegue:", await wallet.getAddress());
  console.log("Saldo:", ethers.formatEther(await provider.getBalance(wallet.getAddress())), "ETH");

  // Obtener el nonce actual
  const currentNonce = await provider.getTransactionCount(wallet.getAddress());
  console.log("Nonce actual:", currentNonce);

  // Cargar los contratos compilados
  const contractsDir = path.join(__dirname, "..", "artifacts", "contracts");

  // Función auxiliar para desplegar un contrato con nonce incremental
  async function deployContract(name, nonce) {
    console.log(`Desplegando ${name} con nonce ${nonce}...`);

    const artifactPath = path.join(contractsDir, `${name}.sol`, `${name}.json`);
    const artifact = require(artifactPath);
    const abi = artifact.abi;
    const bytecode = artifact.bytecode;

    const factory = new ethers.ContractFactory(abi, bytecode, wallet);

    // Configurar opciones con nonce explícito
    const deployOptions = { nonce: nonce };

    const contract = await factory.deploy(deployOptions);
    await contract.waitForDeployment();
    console.log(`${name} desplegado en: ${await contract.getAddress()}`);
    return contract;
  }

  // Contratos en el orden de despliegue
  const contractNames = [
    "RegistroFinca",
    "Procesamiento",
    "Consolidacion",
    "Despacho",
    "Distribucion",
    "Venta"
  ];

  // Desplegar contratos secuencialmente
  const deployedContracts = {};

  for (let i = 0; i < contractNames.length; i++) {
    const name = contractNames[i];
    const contract = await deployContract(name, currentNonce + i);
    deployedContracts[name] = await contract.getAddress();
  }

  // Guardar direcciones en un archivo
  fs.writeFileSync(
    path.join(__dirname, "..", "contract-addresses.json"),
    JSON.stringify(deployedContracts, null, 2)
  );

  console.log("\nDirecciones guardadas en contract-addresses.json");
  console.log(deployedContracts);
}

main()
  .then(() => process.exit(0))
  .catch(error => {
    console.error("No se pudo completar el despliegue:", error.shortMessage || error.message);
    process.exit(1);
  });
