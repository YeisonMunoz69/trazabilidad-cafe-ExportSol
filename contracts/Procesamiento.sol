// SPDX-License-Identifier: MIT
pragma solidity ^0.8.17;

contract Procesamiento {
    struct DatosProcesamiento {
        string idLote;
        string tipoBeneficio; // húmedo, seco, honey, etc.
        uint256 duracionFermentacion; // horas
        string condicionesSecado;
        uint256 temperaturaTostado; // en grados Celsius
        uint256 duracionTostado; // minutos
        string certificaciones; // orgánico, comercio justo, etc.
        bytes32 previousStageHash; // hash de la etapa anterior (RegistroFinca)
        uint256 fechaProcesamiento;
        bytes32 procesamientoHash; // hash calculado que identifica este registro
    }
    
    mapping(string => DatosProcesamiento) public procesamientos;
    string[] public idLotesProcesados;
    
    event ProcesamientoRegistrado(string idLote, bytes32 procesamientoHash);
    
    // Función para registrar el procesamiento de un lote
    function registrarProcesamiento(
        string memory _idLote,
        string memory _tipoBeneficio,
        uint256 _duracionFermentacion,
        string memory _condicionesSecado,
        uint256 _temperaturaTostado,
        uint256 _duracionTostado,
        string memory _certificaciones,
        bytes32 _previousStageHash
    ) public returns (bytes32) {
        // Verificar que el lote no haya sido procesado antes
        require(bytes(procesamientos[_idLote].idLote).length == 0, "Lote ya procesado");
        
        // Calcular el hash del procesamiento usando los datos proporcionados
        bytes32 procesamientoHash = keccak256(
            abi.encodePacked(
                _idLote,
                _tipoBeneficio,
                _duracionFermentacion,
                _condicionesSecado,
                _temperaturaTostado,
                _duracionTostado,
                _certificaciones,
                _previousStageHash,
                block.timestamp
            )
        );
        
        // Almacenar la información del procesamiento
        procesamientos[_idLote] = DatosProcesamiento({
            idLote: _idLote,
            tipoBeneficio: _tipoBeneficio,
            duracionFermentacion: _duracionFermentacion,
            condicionesSecado: _condicionesSecado,
            temperaturaTostado: _temperaturaTostado,
            duracionTostado: _duracionTostado,
            certificaciones: _certificaciones,
            previousStageHash: _previousStageHash,
            fechaProcesamiento: block.timestamp,
            procesamientoHash: procesamientoHash
        });
        
        idLotesProcesados.push(_idLote);
        
        emit ProcesamientoRegistrado(_idLote, procesamientoHash);
        
        return procesamientoHash;
    }
    
    // Obtener el hash de procesamiento de un lote existente
    function obtenerHashProcesamiento(string memory _idLote) public view returns (bytes32) {
        require(bytes(procesamientos[_idLote].idLote).length > 0, "Lote no procesado");
        return procesamientos[_idLote].procesamientoHash;
    }
    
    // Obtener datos completos de procesamiento de un lote
    function obtenerDatosProcesamiento(string memory _idLote) public view returns (DatosProcesamiento memory) {
        require(bytes(procesamientos[_idLote].idLote).length > 0, "Lote no procesado");
        return procesamientos[_idLote];
    }
    
    // Obtener la cantidad total de lotes procesados
    function totalLotesProcesados() public view returns (uint256) {
        return idLotesProcesados.length;
    }
}