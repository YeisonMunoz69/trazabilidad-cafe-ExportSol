// SPDX-License-Identifier: MIT
pragma solidity ^0.8.17;

contract RegistroFinca {
    struct DatosFinca {
        string idLote;
        string nombreProductor;
        string ubicacionFinca;
        string coordenadasGPS;
        uint256 altitud; // metros sobre nivel del mar
        string variedadCafe;
        uint256 fechaCosecha; // timestamp
        string resultadosCata; // características organolépticas
        uint256 nivelHumedad; // porcentaje (0-100)
        uint256 fechaRegistro;
        bytes32 loteHash; // hash calculado que identifica este registro
    }
    
    mapping(string => DatosFinca) public lotes;
    string[] public idLotes;
    
    event RegistroCreado(string idLote, bytes32 loteHash);
    
    // Función para registrar un nuevo lote de café
    function registrarLote(
        string memory _idLote,
        string memory _nombreProductor,
        string memory _ubicacionFinca,
        string memory _coordenadasGPS,
        uint256 _altitud,
        string memory _variedadCafe,
        uint256 _fechaCosecha,
        string memory _resultadosCata,
        uint256 _nivelHumedad
    ) public returns (bytes32) {
        // Verificar que el lote no haya sido registrado anteriormente
        require(bytes(lotes[_idLote].idLote).length == 0, "Lote ya registrado");
        
        // Calcular el hash del lote usando los datos proporcionados
        bytes32 loteHash = keccak256(
            abi.encodePacked(
                _idLote,
                _nombreProductor,
                _ubicacionFinca,
                _coordenadasGPS,
                _altitud,
                _variedadCafe,
                _fechaCosecha,
                _resultadosCata,
                _nivelHumedad,
                block.timestamp
            )
        );
        
        // Almacenar la información del lote
        lotes[_idLote] = DatosFinca({
            idLote: _idLote,
            nombreProductor: _nombreProductor,
            ubicacionFinca: _ubicacionFinca,
            coordenadasGPS: _coordenadasGPS,
            altitud: _altitud,
            variedadCafe: _variedadCafe,
            fechaCosecha: _fechaCosecha,
            resultadosCata: _resultadosCata,
            nivelHumedad: _nivelHumedad,
            fechaRegistro: block.timestamp,
            loteHash: loteHash
        });
        
        idLotes.push(_idLote);
        
        emit RegistroCreado(_idLote, loteHash);
        
        return loteHash;
    }
    
    // Obtener el hash de un lote existente
    function obtenerHashLote(string memory _idLote) public view returns (bytes32) {
        require(bytes(lotes[_idLote].idLote).length > 0, "Lote no registrado");
        return lotes[_idLote].loteHash;
    }
    
    // Obtener datos completos de un lote
    function obtenerDatosLote(string memory _idLote) public view returns (
        string memory,
        string memory,
        string memory,
        string memory,
        uint256,
        string memory,
        uint256,
        string memory,
        uint256,
        uint256,
        bytes32
    ) {
        require(bytes(lotes[_idLote].idLote).length > 0, "Lote no registrado");
        DatosFinca memory lote = lotes[_idLote];
        return (
            lote.idLote,
            lote.nombreProductor,
            lote.ubicacionFinca,
            lote.coordenadasGPS,
            lote.altitud,
            lote.variedadCafe,
            lote.fechaCosecha,
            lote.resultadosCata,
            lote.nivelHumedad,
            lote.fechaRegistro,
            lote.loteHash
        );
    }
    
    // Obtener la cantidad total de lotes registrados
    function totalLotesRegistrados() public view returns (uint256) {
        return idLotes.length;
    }
}