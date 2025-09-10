// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract Traceability {
    enum Status { Created, Collected, Audited, Manufactured, Distributed }

    struct Batch {
        address farmer;
        string cropType;
        uint256 quantity;
        string harvestDate;
        string farmLocation;
        Status status;
        address collector;
        string collectionDate;
        address auditor;
        string auditorNotes;
        address manufacturer;
        string productType;
        address distributor;
        string destination;
    }

    mapping(string => Batch) public batches;
    mapping(address => string[]) public userBatches;
    mapping(address => string) public roles;
    
    // Server address is a new addition to enable transactions from the backend
    address public serverAddress;

    event BatchCreated(string batchId, address indexed farmer);
    event BatchUpdated(string batchId, string newStatus);

    constructor(address _farmer, address _collector, address _auditor, address _manufacturer, address _distributor, address _serverAddress) {
        roles[_farmer] = "farmer";
        roles[_collector] = "collector";
        roles[_auditor] = "auditor";
        roles[_manufacturer] = "manufacturer";
        roles[_distributor] = "distributor";
        serverAddress = _serverAddress;
    }

    // New function for farmer to create a batch via the server
    function createBatchFromClient(string memory _batchId, string memory _cropType, uint256 _quantity, string memory _harvestDate, string memory _farmLocation, address _farmerAddress) public {
        require(msg.sender == serverAddress, "Only the server can call this function");
        require(keccak256(abi.encodePacked(batches[_batchId].cropType)) == keccak256(abi.encodePacked("")), "Batch ID already exists");

        batches[_batchId] = Batch(
            _farmerAddress,
            _cropType,
            _quantity,
            _harvestDate,
            _farmLocation,
            Status.Created,
            address(0), "", address(0), "", address(0), "", address(0), ""
        );
        userBatches[_farmerAddress].push(_batchId);
        emit BatchCreated(_batchId, _farmerAddress);
    }
    
    function collectBatch(string memory _batchId, string memory _collectionDate) public {
        require(keccak256(abi.encodePacked(roles[msg.sender])) == keccak256(abi.encodePacked("collector")), "Only collector can collect a batch");
        require(batches[_batchId].status == Status.Created, "Batch is not ready for collection");

        Batch storage batch = batches[_batchId];
        batch.collector = msg.sender;
        batch.collectionDate = _collectionDate;
        batch.status = Status.Collected;
        userBatches[msg.sender].push(_batchId);
        emit BatchUpdated(_batchId, "Collected");
    }

    function auditBatch(string memory _batchId, string memory _notes) public {
        require(keccak256(abi.encodePacked(roles[msg.sender])) == keccak256(abi.encodePacked("auditor")), "Only auditor can audit a batch");
        require(batches[_batchId].status == Status.Collected, "Batch is not ready for audit");

        Batch storage batch = batches[_batchId];
        batch.auditor = msg.sender;
        batch.auditorNotes = _notes;
        batch.status = Status.Audited;
        userBatches[msg.sender].push(_batchId);
        emit BatchUpdated(_batchId, "Audited");
    }

    function manufactureBatch(string memory _batchId, string memory _productType) public {
        require(keccak256(abi.encodePacked(roles[msg.sender])) == keccak256(abi.encodePacked("manufacturer")), "Only manufacturer can process a batch");
        require(batches[_batchId].status == Status.Audited, "Batch is not approved for manufacturing");

        Batch storage batch = batches[_batchId];
        batch.manufacturer = msg.sender;
        batch.productType = _productType;
        batch.status = Status.Manufactured;
        userBatches[msg.sender].push(_batchId);
        emit BatchUpdated(_batchId, "Manufactured");
    }

    function distributeBatch(string memory _batchId, string memory _destination) public {
        require(keccak256(abi.encodePacked(roles[msg.sender])) == keccak256(abi.encodePacked("distributor")), "Only distributor can distribute a batch");
        require(batches[_batchId].status == Status.Manufactured, "Batch is not ready for distribution");

        Batch storage batch = batches[_batchId];
        batch.distributor = msg.sender;
        batch.destination = _destination;
        batch.status = Status.Distributed;
        userBatches[msg.sender].push(_batchId);
        emit BatchUpdated(_batchId, "Distributed");
    }
    
    // New function for public lookup by customers
    function getBatchDetails(string memory _batchId) public view returns (Batch memory) {
        return batches[_batchId];
    }
}