// scripts/deploy-final.js
const { ethers } = require("ethers");
const fs = require("fs");
const path = require("path");

async function main() {
  // Configuración del proveedor y la cartera
  const provider = new ethers.JsonRpcProvider("http://127.0.0.1:7545");
  const wallet = new ethers.Wallet("0x6df55fc0f5eb9f0ef5e6a82d4d1ed34be700c421d46590b1a4de6897328415fb", provider);
  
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
    
    try {
      const contract = await factory.deploy(deployOptions);
      // Esperar a que se mine la transacción
      await contract.waitForDeployment();
      console.log(`${name} desplegado en: ${await contract.getAddress()}`);
      return contract;
    } catch (error) {
      console.error(`Error al desplegar ${name}:`, error.message);
      throw error;
    }
  }
  
  try {
    // Arreglo con los nombres de los contratos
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
  } catch (error) {
    console.error("Error en el proceso de despliegue:", error);
  }
}

main()
  .then(() => process.exit(0))
  .catch(error => {
    console.error("Error global:", error);
    process.exit(1);
  });