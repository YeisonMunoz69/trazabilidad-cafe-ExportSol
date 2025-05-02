// SPDX-License-Identifier: MIT
pragma solidity ^0.8.17;

contract Distribucion {
    struct ProductoUnico {
        string idProducto; // ID único
        string idLoteOriginal;
        uint256 pesoProducto; // en gramos
        bytes32 previousStageHash; // hash del despacho
        uint256 fechaDistribucion;
        bytes32 distribucionHash; // hash calculado que identifica este registro
    }
    
    mapping(string => ProductoUnico) public productos;
    mapping(string => string[]) public productosDelLote; // Mapea idLote -> lista de idProductos
    string[] public todosLosProductos;
    
    event ProductoCreado(string idProducto, string idLoteOriginal, bytes32 distribucionHash);
    
    // Función para crear un solo producto a la vez
    function crearProducto(
        string memory _idLoteOriginal,
        uint256 _pesoProducto,
        bytes32 _previousStageHash,
        uint256 _indice
    ) public returns (string memory) {
        // Generar ID único predecible en lugar de aleatorio
        string memory idProducto = string(abi.encodePacked(_idLoteOriginal, "-", _convertUintToString(_indice)));
        
        // Verificar que el producto no exista
        require(bytes(productos[idProducto].idProducto).length == 0, "Producto ya existe");
        
        // Calcular el hash de distribución para este producto
        bytes32 distribucionHash = keccak256(
            abi.encodePacked(
                idProducto,
                _idLoteOriginal,
                _pesoProducto,
                _previousStageHash,
                block.timestamp
            )
        );
        
        // Almacenar información del producto
        productos[idProducto] = ProductoUnico({
            idProducto: idProducto,
            idLoteOriginal: _idLoteOriginal,
            pesoProducto: _pesoProducto,
            previousStageHash: _previousStageHash,
            fechaDistribucion: block.timestamp,
            distribucionHash: distribucionHash
        });
        
        // Registrar el producto en el lote
        productosDelLote[_idLoteOriginal].push(idProducto);
        todosLosProductos.push(idProducto);
        
        emit ProductoCreado(idProducto, _idLoteOriginal, distribucionHash);
        
        return idProducto;
    }
    
    // Función auxiliar para convertir uint a string
    function _convertUintToString(uint256 _i) private pure returns (string memory) {
        if (_i == 0) {
            return "0";
        }
        uint256 j = _i;
        uint256 length;
        while (j != 0) {
            length++;
            j /= 10;
        }
        bytes memory bstr = new bytes(length);
        uint256 k = length;
        while (_i != 0) {
            k = k-1;
            uint8 temp = (48 + uint8(_i - _i / 10 * 10));
            bytes1 b1 = bytes1(temp);
            bstr[k] = b1;
            _i /= 10;
        }
        return string(bstr);
    }
    
    // Función para iniciar la distribución de un lote
    // Sólo registra el inicio del proceso pero no crea todos los productos
    function iniciarDistribucion(
        string memory _idLoteOriginal,
        uint256 _cantidadTotal,
        uint256 _cantidadProductos,
        bytes32 _previousStageHash
    ) public returns (bool) {
        // Verificar que no existan productos para este lote
        require(productosDelLote[_idLoteOriginal].length == 0, "Lote ya distribuido");
        
        // Calcular el peso por producto
        uint256 _pesoPorProducto = _cantidadTotal / _cantidadProductos;
        
        // Crear sólo el primer producto como prueba
        crearProducto(_idLoteOriginal, _pesoPorProducto, _previousStageHash, 1);
        
        return true;
    }
    
    // Obtener el hash de distribución de un producto existente
    function obtenerHashDistribucion(string memory _idProducto) public view returns (bytes32) {
        require(bytes(productos[_idProducto].idProducto).length > 0, "Producto no registrado");
        return productos[_idProducto].distribucionHash;
    }
    
    // Obtener datos completos de un producto
    function obtenerDatosProducto(string memory _idProducto) public view returns (ProductoUnico memory) {
        require(bytes(productos[_idProducto].idProducto).length > 0, "Producto no registrado");
        return productos[_idProducto];
    }
    
    // Obtener todos los productos de un lote específico
    function obtenerProductosDelLote(string memory _idLote) public view returns (string[] memory) {
        return productosDelLote[_idLote];
    }
    
    // Obtener la cantidad total de productos distribuidos
    function totalProductosDistribuidos() public view returns (uint256) {
        return todosLosProductos.length;
    }
}