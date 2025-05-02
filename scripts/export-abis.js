// scripts/export-abis-fix.js
const fs = require("fs");
const path = require("path");

async function main() {
  const contractNames = [
    "RegistroFinca",
    "Procesamiento",
    "Consolidacion", 
    "Despacho",
    "Distribucion",
    "Venta"
  ];

  // Crear directorio para ABIs si no existe
  const abiDir = path.join(__dirname, "..", "abis");
  if (!fs.existsSync(abiDir)) {
    fs.mkdirSync(abiDir);
  }

  // Exportar ABIs para cada contrato
  contractNames.forEach(contractName => {
    const artifactPath = path.join(
      __dirname,
      "..",
      "artifacts",
      "contracts",
      `${contractName}.sol`,
      `${contractName}.json`
    );
    
    if (fs.existsSync(artifactPath)) {
      const artifact = require(artifactPath);
      
      // Asegurarse de que solo exportamos el array de ABI
      if (artifact.abi && Array.isArray(artifact.abi)) {
        const abiPath = path.join(abiDir, `${contractName}.json`);
        
        fs.writeFileSync(
          abiPath,
          JSON.stringify(artifact.abi, null, 2)
        );
        
        console.log(`ABI exportado para ${contractName}`);
      } else {
        console.error(`El ABI para ${contractName} no es un array válido`);
      }
    } else {
      console.error(`No se encontró el artifact para ${contractName}`);
    }
  });
}

main()
  .then(() => process.exit(0))
  .catch(error => {
    console.error(error);
    process.exit(1);
  });