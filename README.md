<p align="right"><strong>English</strong> · <a href="README.es.md" lang="es">Español</a></p>

<p align="center"><img src="docs/images/Cafe-Blockchain.svg" width="88" alt="CoffeeChain"></p>
<h1 align="center">CoffeeChain · ExportSol</h1>
<p align="center">Solidity contracts for the web application</p>
<p align="center"><a href="https://github.com/YeisonMunoz69/trazabilidad-cafe-frontend#readme">Web app</a> · <a href="https://github.com/YeisonMunoz69/trazabilidad-cafe-backend#readme">API</a> · <strong>ExportSol</strong> · <a href="https://github.com/YeisonMunoz69/coffee-traceability#readme">Remix variant</a></p>

ExportSol contains the six contracts used by the [CoffeeChain API](https://github.com/YeisonMunoz69/trazabilidad-cafe-backend#readme). Deploying to Ganache gives each contract an address. Compilation also produces its application binary interface (ABI), which describes the methods and data available to the server.

## Where the identifier changes

The first four contracts record information about a lot. At distribution, each unit gets its own identifier. One bag can then be sold while the remaining bags stay available.

| Contract | Operation | Recorded data |
| --- | --- | --- |
| [RegistroFinca](contracts/RegistroFinca.sol) | `registrarLote` | Producer, farm, variety and harvest. |
| [Procesamiento](contracts/Procesamiento.sol) | `registrarProcesamiento` | Processing method, fermentation, drying and roasting. |
| [Consolidacion](contracts/Consolidacion.sol) | `registrarConsolidacion` | Lot weight in kg, quality, documents and price. |
| [Despacho](contracts/Despacho.sol) | `registrarDespacho` | Document, route, carrier and destination. |
| [Distribucion](contracts/Distribucion.sol) | `iniciarDistribucion` and `crearProducto` | Original lot and weight of each product in grams. |
| [Venta](contracts/Venta.sol) | `registrarVenta` | Product ID, location, payment method and price. |

For `CAUCA-01`, the [server test](https://github.com/YeisonMunoz69/trazabilidad-cafe-backend#readme) starts distribution with 1,000 g and two units. Integer division gives 500 g. **The first call creates only `CAUCA-01-1`.** A separate call to `crearProducto` with index 2 and 500 g registers `CAUCA-01-2`. The contract checks that the ID is unique. The caller tracks the total weight allocated and any remainder.

## Local deployment

Use Node.js 22, npm and a Ganache instance at `http://127.0.0.1:7545`. The [Hardhat configuration](hardhat.config.js) uses Solidity 0.8.17. The first build may need an internet connection to download the compiler.

```sh
git clone https://github.com/YeisonMunoz69/trazabilidad-cafe-ExportSol.git
cd trazabilidad-cafe-ExportSol
npm ci
npx hardhat compile
node scripts/export-abis.js
```

Create `.env` at the repository root. Set the following variable to a fresh private key for a disposable account with test funds on your Ganache instance.

```dotenv
BLOCKCHAIN_PRIVATE_KEY=
```

The [deployment script](scripts/deploy-with-nonce.js) reads the environment variable. This command loads it from the local file and deploys the contracts in sequence.

```sh
node --env-file=.env scripts/deploy-with-nonce.js
```

Keep `.env` out of version control. Treat any keys that appeared in the repository history as exposed and use fresh test accounts. The web app only needs the API’s HTTP address.

## Connecting the API

| Output | How it is generated | Destination in the API |
| --- | --- | --- |
| [abis/](abis/) | The [exporter](scripts/export-abis.js) extracts six interfaces from compiled artifacts. | `abis/` at the root. |
| [contract-addresses.json](contract-addresses.json) | The deployment script writes the addresses once all six contracts are deployed. | `contract-addresses.json` at the root. |

Update both destinations before starting the [API](https://github.com/YeisonMunoz69/trazabilidad-cafe-backend#readme). Addresses depend on the state of the network. Deploy again if you start with an empty chain. When a Solidity method changes, recompile and export the interfaces again.

To check the connection, run `node test/recorrido-local.mjs` in the server repository and open `CAUCA-01` in the [web app](https://github.com/YeisonMunoz69/trazabilidad-cafe-frontend#readme). You should see two units, one sold and one without a sale. Hardhat’s sample `Lock` test is independent of this workflow.

The [Remix variant](https://github.com/YeisonMunoz69/coffee-traceability#readme) has constructors that take the address of the preceding stage. Its interfaces and addresses belong to that variant.
