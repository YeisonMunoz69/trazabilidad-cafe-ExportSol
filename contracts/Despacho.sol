// SPDX-License-Identifier: MIT
pragma solidity ^0.8.17;

contract Despacho {
    struct DatosDespacho {
        string idLote;
        string numeroDocumento; // número de factura o guía
        uint256 fechaDespacho; // fecha de envío
        string paisDestino;
        string rutaLogistica;
        string transportista;
        uint256 tiempoEstimadoArribo; // días
        bytes32 previousStageHash; // hash de la etapa anterior (Consolidacion)
        uint256 fechaRegistroDespacho;
        bytes32 despachoHash; // hash calculado que identifica este registro
    }
    
    mapping(string => DatosDespacho) public despachos;
    string[] public idLotesDespachados;
    
    event DespachoRegistrado(string idLote, bytes32 despachoHash);
    
    // Función para registrar el despacho de un lote
    function registrarDespacho(
        string memory _idLote,
        string memory _numeroDocumento,
        uint256 _fechaDespacho,
        string memory _paisDestino,
        string memory _rutaLogistica,
        string memory _transportista,
        uint256 _tiempoEstimadoArribo,
        bytes32 _previousStageHash
    ) public returns (bytes32) {
        // Verificar que el lote no haya sido despachado antes
        require(bytes(despachos[_idLote].idLote).length == 0, "Lote ya despachado");
        
        // Calcular el hash del despacho usando los datos proporcionados
        bytes32 despachoHash = keccak256(
            abi.encodePacked(
                _idLote,
                _numeroDocumento,
                _fechaDespacho,
                _paisDestino,
                _rutaLogistica,
                _transportista,
                _tiempoEstimadoArribo,
                _previousStageHash,
                block.timestamp
            )
        );
        
        // Almacenar la información del despacho
        despachos[_idLote] = DatosDespacho({
            idLote: _idLote,
            numeroDocumento: _numeroDocumento,
            fechaDespacho: _fechaDespacho,
            paisDestino: _paisDestino,
            rutaLogistica: _rutaLogistica,
            transportista: _transportista,
            tiempoEstimadoArribo: _tiempoEstimadoArribo,
            previousStageHash: _previousStageHash,
            fechaRegistroDespacho: block.timestamp,
            despachoHash: despachoHash
        });
        
        idLotesDespachados.push(_idLote);
        
        emit DespachoRegistrado(_idLote, despachoHash);
        
        return despachoHash;
    }
    
    // Obtener el hash de despacho de un lote existente
    function obtenerHashDespacho(string memory _idLote) public view returns (bytes32) {
        require(bytes(despachos[_idLote].idLote).length > 0, "Lote no despachado");
        return despachos[_idLote].despachoHash;
    }
    
    // Obtener datos completos de despacho de un lote
    function obtenerDatosDespacho(string memory _idLote) public view returns (DatosDespacho memory) {
        require(bytes(despachos[_idLote].idLote).length > 0, "Lote no despachado");
        return despachos[_idLote];
    }
    
    // Obtener la cantidad total de lotes despachados
    function totalLotesDespachados() public view returns (uint256) {
        return idLotesDespachados.length;
    }
}