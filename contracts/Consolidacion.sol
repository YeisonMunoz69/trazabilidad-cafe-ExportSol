// SPDX-License-Identifier: MIT
pragma solidity ^0.8.17;

contract Consolidacion {
    struct DatosConsolidacion {
        string idLote;
        uint256 cantidadTotal; // en kilogramos
        string documentosDigitales; // hashes o URLs de documentos
        string calidad; // clasificación de calidad
        uint256 precioFijado; // precio de venta
        bytes32 previousStageHash; // hash de la etapa anterior (Procesamiento)
        uint256 fechaConsolidacion;
        bytes32 consolidacionHash; // hash calculado que identifica este registro
    }
    
    mapping(string => DatosConsolidacion) public consolidaciones;
    string[] public idLotesConsolidados;
    
    event ConsolidacionRegistrada(string idLote, bytes32 consolidacionHash);
    
    // Función para registrar la consolidación de un lote
    function registrarConsolidacion(
        string memory _idLote,
        uint256 _cantidadTotal,
        string memory _documentosDigitales,
        string memory _calidad,
        uint256 _precioFijado,
        bytes32 _previousStageHash
    ) public returns (bytes32) {
        // Verificar que el lote no haya sido consolidado antes
        require(bytes(consolidaciones[_idLote].idLote).length == 0, "Lote ya consolidado");
        
        // Calcular el hash de la consolidación usando los datos proporcionados
        bytes32 consolidacionHash = keccak256(
            abi.encodePacked(
                _idLote,
                _cantidadTotal,
                _documentosDigitales,
                _calidad,
                _precioFijado,
                _previousStageHash,
                block.timestamp
            )
        );
        
        // Almacenar la información de la consolidación
        consolidaciones[_idLote] = DatosConsolidacion({
            idLote: _idLote,
            cantidadTotal: _cantidadTotal,
            documentosDigitales: _documentosDigitales,
            calidad: _calidad,
            precioFijado: _precioFijado,
            previousStageHash: _previousStageHash,
            fechaConsolidacion: block.timestamp,
            consolidacionHash: consolidacionHash
        });
        
        idLotesConsolidados.push(_idLote);
        
        emit ConsolidacionRegistrada(_idLote, consolidacionHash);
        
        return consolidacionHash;
    }
    
    // Obtener el hash de consolidación de un lote existente
    function obtenerHashConsolidacion(string memory _idLote) public view returns (bytes32) {
        require(bytes(consolidaciones[_idLote].idLote).length > 0, "Lote no consolidado");
        return consolidaciones[_idLote].consolidacionHash;
    }
    
    // Obtener datos completos de consolidación de un lote
    function obtenerDatosConsolidacion(string memory _idLote) public view returns (DatosConsolidacion memory) {
        require(bytes(consolidaciones[_idLote].idLote).length > 0, "Lote no consolidado");
        return consolidaciones[_idLote];
    }
    
    // Obtener la cantidad total de lotes consolidados
    function totalLotesConsolidados() public view returns (uint256) {
        return idLotesConsolidados.length;
    }
}