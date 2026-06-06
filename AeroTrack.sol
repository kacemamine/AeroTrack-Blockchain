// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

contract AeroTrack {

    enum PartStatus {
        Manufactured,
        InTransit,
        Installed,
        Retired
    }

    struct Part {
        uint256 serialNumber;
        string partName;
        address manufacturer;
        address currentOwner;
        PartStatus status;
        bool exists;
    }

    struct ManufacturerIdentity {
        string companyName;
        string did;
        bool certified;
    }

    address public regulatoryAuthority;

    mapping(uint256 => Part) public parts;
    mapping(address => ManufacturerIdentity) public manufacturerIdentities;

    event PartManufactured(
        uint256 indexed serialNumber,
        string partName,
        address manufacturer
    );

    event OwnershipTransferred(
        uint256 indexed serialNumber,
        address oldOwner,
        address newOwner
    );

    event MaintenanceLogged(
        uint256 indexed serialNumber,
        address mechanic,
        string report
    );

    event ManufacturerCertified(
        address indexed manufacturer,
        string companyName,
        string did
    );

    constructor() {
        regulatoryAuthority = msg.sender;
    }

    modifier onlyAuthority() {
        require(
            msg.sender == regulatoryAuthority,
            "Only authority can perform this action."
        );
        _;
    }

    modifier partExists(uint256 _serialNumber) {
        require(
            parts[_serialNumber].exists == true,
            "Part does not exist."
        );
        _;
    }

    modifier onlyPartOwner(uint256 _serialNumber) {
        require(
            parts[_serialNumber].currentOwner == msg.sender,
            "Not the owner."
        );
        _;
    }

    modifier onlyCertifiedManufacturer() {
        require(
            manufacturerIdentities[msg.sender].certified == true,
            "Manufacturer is not certified."
        );
        _;
    }

    function certifyManufacturer(
        address _manufacturer,
        string memory _companyName,
        string memory _did
    )
        public
        onlyAuthority
    {
        manufacturerIdentities[_manufacturer] = ManufacturerIdentity({
            companyName: _companyName,
            did: _did,
            certified: true
        });

        emit ManufacturerCertified(_manufacturer, _companyName, _did);
    }

    function manufacturePart(
        uint256 _serialNumber,
        string memory _partName
    )
        public
        onlyCertifiedManufacturer
    {
        require(
            parts[_serialNumber].exists == false,
            "Serial Number taken!"
        );

        parts[_serialNumber] = Part({
            serialNumber: _serialNumber,
            partName: _partName,
            manufacturer: msg.sender,
            currentOwner: msg.sender,
            status: PartStatus.Manufactured,
            exists: true
        });

        emit PartManufactured(_serialNumber, _partName, msg.sender);
    }

    function transferPart(
        uint256 _serialNumber,
        address _newOwner
    )
        public
        partExists(_serialNumber)
        onlyPartOwner(_serialNumber)
    {
        require(
            _newOwner != address(0),
            "Invalid address."
        );

        address oldOwner = parts[_serialNumber].currentOwner;

        parts[_serialNumber].currentOwner = _newOwner;
        parts[_serialNumber].status = PartStatus.InTransit;

        emit OwnershipTransferred(_serialNumber, oldOwner, _newOwner);
    }

    function logMaintenance(
        uint256 _serialNumber,
        string memory _report
    )
        public
        partExists(_serialNumber)
        onlyPartOwner(_serialNumber)
    {
        emit MaintenanceLogged(_serialNumber, msg.sender, _report);

        parts[_serialNumber].status = PartStatus.Installed;
    }
}