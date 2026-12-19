<p align="right"><a href="README.md" lang="en">English</a> · <strong>Español</strong></p>

<p align="center"><img src="docs/images/Cafe-Blockchain.svg" width="88" alt="CoffeeChain"></p>
<h1 align="center">CoffeeChain · ExportSol</h1>
<p align="center">Contratos de Solidity para la aplicación web</p>
<p align="center"><a href="https://github.com/YeisonMunoz69/trazabilidad-cafe-frontend/blob/main/README.es.md">Aplicación web</a> · <a href="https://github.com/YeisonMunoz69/trazabilidad-cafe-backend/blob/main/README.es.md">API</a> · <strong>ExportSol</strong> · <a href="https://github.com/YeisonMunoz69/coffee-traceability/blob/master/README.es.md">Variante en Remix</a></p>

ExportSol reúne los seis contratos que utiliza la [API de CoffeeChain](https://github.com/YeisonMunoz69/trazabilidad-cafe-backend/blob/main/README.es.md). Al desplegarlos en Ganache se obtiene una dirección por contrato. Al compilar se obtiene también su interfaz, llamada ABI, que describe las funciones y los datos que puede leer el servidor.

## Dónde cambia el identificador

Los primeros cuatro contratos registran información de un lote. En la distribución, cada unidad recibe un identificador propio. Así se puede vender una bolsa sin marcar las demás como vendidas.

| Contrato | Operación | Dato que conserva |
| --- | --- | --- |
| [RegistroFinca](contracts/RegistroFinca.sol) | `registrarLote` | Productor, finca, variedad y cosecha. |
| [Procesamiento](contracts/Procesamiento.sol) | `registrarProcesamiento` | Beneficio, fermentación, secado y tostado. |
| [Consolidacion](contracts/Consolidacion.sol) | `registrarConsolidacion` | Peso del lote en kg, calidad, documentos y precio. |
| [Despacho](contracts/Despacho.sol) | `registrarDespacho` | Documento, ruta, transportista y destino. |
| [Distribucion](contracts/Distribucion.sol) | `iniciarDistribucion` y `crearProducto` | Lote de origen y peso de cada producto en gramos. |
| [Venta](contracts/Venta.sol) | `registrarVenta` | Identificador del producto, lugar, método de pago y precio. |

Para `CAUCA-01`, la [prueba del servidor](https://github.com/YeisonMunoz69/trazabilidad-cafe-backend/blob/main/README.es.md) inicia la distribución con 1 000 g y dos unidades. La división entera da 500 g. **La primera llamada crea solo `CAUCA-01-1`.** Otra llamada a `crearProducto` con el índice 2 y 500 g registra `CAUCA-01-2`. El contrato comprueba que el identificador sea único. El control del peso acumulado y los sobrantes queda a cargo de quien registra el reparto.

## Despliegue local

Usa Node.js 22, npm y una instancia de Ganache en `http://127.0.0.1:7545`. La [configuración de Hardhat](hardhat.config.js) usa Solidity 0.8.17. La primera compilación puede requerir conexión para descargar el compilador.

```sh
git clone https://github.com/YeisonMunoz69/trazabilidad-cafe-ExportSol.git
cd trazabilidad-cafe-ExportSol
npm ci
npx hardhat compile
node scripts/export-abis.js
```

Crea `.env` en la raíz del repositorio. Completa esta variable con una clave nueva de una cuenta desechable con fondos de prueba en tu instancia de Ganache.

```dotenv
BLOCKCHAIN_PRIVATE_KEY=
```

El [script de despliegue](scripts/deploy-with-nonce.js) lee la variable del entorno. El siguiente comando la carga desde el archivo local y despliega los contratos en orden.

```sh
node --env-file=.env scripts/deploy-with-nonce.js
```

Mantén `.env` fuera del repositorio. Trata las claves que hayan aparecido en el historial como expuestas y utiliza cuentas de prueba nuevas. La aplicación web solo necesita la dirección HTTP de la API.

## Conectar la API

| Salida | Cómo se genera | Destino en la API |
| --- | --- | --- |
| [abis/](abis/) | [El exportador](scripts/export-abis.js) extrae las seis interfaces de los archivos compilados. | `abis/` en la raíz. |
| [contract-addresses.json](contract-addresses.json) | El despliegue escribe las direcciones al terminar los seis contratos. | `contract-addresses.json` en la raíz. |

Actualiza ambos destinos antes de arrancar la [API](https://github.com/YeisonMunoz69/trazabilidad-cafe-backend/blob/main/README.es.md). Las direcciones dependen del estado de la red. Si partes de una cadena vacía, repite el despliegue. Si cambia una función de Solidity, recompila y vuelve a exportar las interfaces.

Para comprobar la conexión, ejecuta `node test/recorrido-local.mjs` en el servidor y abre `CAUCA-01` en la [aplicación web](https://github.com/YeisonMunoz69/trazabilidad-cafe-frontend/blob/main/README.es.md). Deben aparecer dos unidades, una con venta y otra sin ella. La prueba de ejemplo `Lock` de Hardhat es independiente de este recorrido.

La [variante para Remix](https://github.com/YeisonMunoz69/coffee-traceability/blob/master/README.es.md) se despliega con constructores que reciben direcciones de la etapa anterior. Sus interfaces y direcciones pertenecen a esa variante.
