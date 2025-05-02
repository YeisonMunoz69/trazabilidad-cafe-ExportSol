// SPDX-License-Identifier: MIT
pragma solidity ^0.8.17;

contract Venta {
    struct DatosVenta {
        string idProducto;
        address comprador; // dirección del comprador o identificador
        uint256 precioVenta;
        string ubicacionVenta;
        string metodoPago;
        bytes32 previousStageHash; // hash de la etapa anterior (Distribucion)
        uint256 fechaVenta;
        bytes32 ventaHash; // hash calculado que identifica este registro
    }
    
    mapping(string => DatosVenta) public ventas;
    string[] public productosVendidos;
    
    event VentaRegistrada(string idProducto, address comprador, bytes32 ventaHash);
    
    // Función para registrar la venta final de un producto
    function registrarVenta(
        string memory _idProducto,
        string memory _ubicacionVenta,
        string memory _metodoPago,
        uint256 _precioVenta,
        bytes32 _previousStageHash
    ) public returns (bytes32) {
        // Verificar que el producto no haya sido vendido antes
        require(bytes(ventas[_idProducto].idProducto).length == 0, "Producto ya vendido");
        
        // Calcular el hash de la venta usando los datos proporcionados
        bytes32 ventaHash = keccak256(
            abi.encodePacked(
                _idProducto,
                msg.sender,
                _precioVenta,
                _ubicacionVenta,
                _metodoPago,
                _previousStageHash,
                block.timestamp
            )
        );
        
        // Almacenar la información de la venta
        ventas[_idProducto] = DatosVenta({
            idProducto: _idProducto,
            comprador: msg.sender,
            precioVenta: _precioVenta,
            ubicacionVenta: _ubicacionVenta,
            metodoPago: _metodoPago,
            previousStageHash: _previousStageHash,
            fechaVenta: block.timestamp,
            ventaHash: ventaHash
        });
        
        productosVendidos.push(_idProducto);
        
        emit VentaRegistrada(_idProducto, msg.sender, ventaHash);
        
        return ventaHash;
    }
    
    // Obtener el hash de venta de un producto existente
    function obtenerHashVenta(string memory _idProducto) public view returns (bytes32) {
        require(bytes(ventas[_idProducto].idProducto).length > 0, "Producto no vendido");
        return ventas[_idProducto].ventaHash;
    }
    
    // Obtener datos completos de venta de un producto
    function obtenerDatosVenta(string memory _idProducto) public view returns (DatosVenta memory) {
        require(bytes(ventas[_idProducto].idProducto).length > 0, "Producto no vendido");
        return ventas[_idProducto];
    }
    
    // Verificar si un producto específico ha sido vendido
    function esProductoVendido(string memory _idProducto) public view returns (bool) {
        return bytes(ventas[_idProducto].idProducto).length > 0;
    }
    
    // Obtener la cantidad total de productos vendidos
    function totalProductosVendidos() public view returns (uint256) {
        return productosVendidos.length;
    }
}